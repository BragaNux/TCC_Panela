import React, { useEffect, useState } from 'react';
import {
  View, Text, TouchableOpacity, ScrollView, TextInput, Alert,
  StyleSheet, ActivityIndicator,
} from 'react-native';
import { SafeAreaView } from 'react-native-safe-area-context';
import { LinearGradient } from 'expo-linear-gradient';
import Button from '../components/Button';
import { Card } from '../components/Card';
import { api } from '../services/api';
import { colors } from '../constants/colors';
import { Sparkles, TrendingUp, ChevronRight } from 'lucide-react-native';
import { RateioIcon } from '../components/icons/RateioIcon';
import AiResultCard from '../components/AiResultCard';
import { useGroupsStore } from '../store/groups';
import { useFocusEffect } from '@react-navigation/native';
import { formatCurrency } from '../utils/formatters';

export default function RateioScreen() {
  const [grupoId, setGrupoId] = useState('');
  const [saldos, setSaldos] = useState<any[]>([]);
  const [nomesPorUsuario, setNomesPorUsuario] = useState<Record<string, string>>({});
  const [loading, setLoading] = useState(false);
  const [mensagem, setMensagem] = useState<string | null>(null);

  // Planejamento IA
  const [planGrupoId, setPlanGrupoId] = useState('');
  const [planDescricao, setPlanDescricao] = useState('');
  const [planNumPessoas, setPlanNumPessoas] = useState('');
  const [planLoading, setPlanLoading] = useState(false);
  const [planResult, setPlanResult] = useState<string | null>(null);

  const store = useGroupsStore();
  const ativos = (store.groups || []).filter((g: any) => !g.finalizado);
  const finalizados = (store.groups || []).filter((g: any) => !!g.finalizado);

  useEffect(() => { store.fetchGroups().catch(() => {}); }, []);
  useFocusEffect(
    React.useCallback(() => {
      store.fetchGroups().catch(() => {});
      return () => {};
    }, [])
  );

  const calcular = async () => {
    if (!grupoId) {
      Alert.alert('Selecione um grupo', 'Escolha um grupo finalizado para calcular o rateio.');
      return;
    }
    setLoading(true);
    setMensagem(null);
    try {
      const [resumoRes, membrosRes] = await Promise.all([
        api.get(`/reports/group/${grupoId}/summary`),
        api.get(`/groups/${grupoId}/members`),
      ]);
      const resumo = resumoRes.data || {};
      const saldosArray = Object.values(resumo.Saldos || {}).map((s: any) => ({
        UsuarioId: s.UserId,
        Saldo: Number(s.Saldo),
      }));
      setSaldos(saldosArray);
      if (saldosArray.length === 0) setMensagem('Sem dados de rateio para este grupo.');
      const nomes: Record<string, string> = {};
      (membrosRes.data || []).forEach((mm: any) => {
        const uid = mm.UserId ?? mm.userId;
        nomes[uid] = mm.Nome ?? mm.nome ?? uid;
      });
      Object.values(resumo.Saldos || {}).forEach((s: any) => {
        const uid = s.UserId;
        if (!nomes[uid]) nomes[uid] = s.UserNome ?? `Usuário`;
      });
      setNomesPorUsuario(nomes);
    } catch (err: any) {
      Alert.alert('Erro ao calcular', err?.message || 'Tente novamente mais tarde.');
      setSaldos([]);
    } finally {
      setLoading(false);
    }
  };

  const handlePlanEvent = async () => {
    if (!planDescricao.trim()) {
      Alert.alert('Descreva o evento', 'Informe o tipo de evento para que a IA possa planejar.');
      return;
    }
    setPlanLoading(true);
    setPlanResult(null);
    try {
      const gid = planGrupoId || undefined;
      const endpoint = gid ? `/ai/group/${gid}/plan` : `/ai/plan`;
      const numP = planNumPessoas ? parseInt(planNumPessoas, 10) : undefined;
      const res = await api.post(endpoint, {
        descricaoEvento: planDescricao.trim(),
        numeroPessoas: numP,
        contextoAdicional: null,
      });
      setPlanResult(res.data?.plan || '');
    } catch (err: any) {
      Alert.alert('Erro', err?.response?.data?.message || 'Não foi possível gerar o planejamento.');
    } finally {
      setPlanLoading(false);
    }
  };

  return (
    <SafeAreaView style={{ flex: 1, backgroundColor: colors.background.secondary }}>
      <LinearGradient colors={['#059669', '#10b981']} start={{ x: 0, y: 0 }} end={{ x: 1, y: 1 }} style={styles.header}>
        <View style={{ flexDirection: 'row', alignItems: 'center', gap: 10 }}>
          <RateioIcon size={22} color="#fff" />
          <Text style={styles.headerTitle}>Rateio & Planejamento</Text>
        </View>
        <Text style={styles.headerSub}>Calcule saldos e planeje eventos com IA</Text>
      </LinearGradient>

      <ScrollView style={{ flex: 1 }} contentContainerStyle={{ padding: 16, paddingBottom: 40 }}>

        {/* Planejamento IA */}
        <Card style={styles.planCard}>
          <View style={styles.sectionHeader}>
            <Sparkles size={18} color="#8b5cf6" />
            <Text style={styles.sectionTitle}>Planejar Evento com IA</Text>
          </View>
          <Text style={styles.sectionSub}>
            A IA ajuda com quantidades, custos e organização ANTES do evento acontecer.
          </Text>

          {ativos.length > 0 && (
            <>
              <Text style={styles.fieldLabel}>Vincular a um grupo (opcional)</Text>
              {ativos.map((g) => (
                <TouchableOpacity
                  key={g.id}
                  onPress={() => {
                    const selecionando = planGrupoId !== g.id;
                    setPlanGrupoId(selecionando ? g.id : '');
                    setPlanNumPessoas(selecionando ? String(g.memberCount ?? '') : '');
                  }}
                  style={styles.groupOption}
                >
                  <View style={[styles.radio, planGrupoId === g.id && styles.radioActive]} />
                  <View style={{ flex: 1 }}>
                    <Text style={styles.groupOptionName} numberOfLines={1}>{g.nome}</Text>
                    <Text style={styles.groupOptionSub}>{g.memberCount ?? 0} membros</Text>
                  </View>
                </TouchableOpacity>
              ))}
            </>
          )}

          <Text style={styles.fieldLabel}>Descreva o evento *</Text>
          <Text style={styles.fieldHint}>Quanto mais detalhes (local, tipo de comida, orçamento, preferências), melhor o plano da IA.</Text>
          <TextInput
            style={styles.input}
            placeholder="Ex: churrasco no sítio, festa de aniversário, jantar em grupo..."
            placeholderTextColor="#9ca3af"
            value={planDescricao}
            onChangeText={setPlanDescricao}
            multiline
            numberOfLines={3}
          />

          <Text style={styles.fieldLabel}>Número de pessoas</Text>
          <TextInput
            style={[styles.input, !!planGrupoId && styles.inputLocked]}
            placeholder="Ex: 10"
            placeholderTextColor="#9ca3af"
            value={planNumPessoas}
            onChangeText={setPlanNumPessoas}
            keyboardType="number-pad"
            editable={!planGrupoId}
          />
          {!!planGrupoId && (
            <Text style={styles.fieldHint}>Preenchido automaticamente com os membros do grupo selecionado.</Text>
          )}

          <Button
            title={planLoading ? 'Gerando planejamento...' : 'Gerar Planejamento com IA'}
            onPress={handlePlanEvent}
            disabled={planLoading || !planDescricao.trim()}
            style={{ marginTop: 12 }}
            icon={<Sparkles size={16} color="#fff" />}
          />

          {planResult ? (
            <AiResultCard title="Plano gerado pela IA" content={planResult} />
          ) : null}
        </Card>

        {/* Rateio */}
        <Card style={styles.rateioCard}>
          <View style={styles.sectionHeader}>
            <TrendingUp size={18} color="#059669" />
            <Text style={[styles.sectionTitle, { color: '#059669' }]}>Calcular Rateio</Text>
          </View>
          <Text style={styles.sectionSub}>Visualize quem deve pagar ou receber em grupos finalizados.</Text>

          {finalizados.length === 0 ? (
            <Text style={{ color: '#6b7280', fontStyle: 'italic', fontSize: 14 }}>
              Você não possui grupos finalizados ainda.
            </Text>
          ) : (
            finalizados.map((g) => (
              <TouchableOpacity
                key={g.id}
                onPress={() => setGrupoId(g.id)}
                style={styles.groupOption}
              >
                <View style={[styles.radio, grupoId === g.id && styles.radioActive]} />
                <View style={{ flex: 1 }}>
                  <Text style={styles.groupOptionName} numberOfLines={1}>{g.nome}</Text>
                  <Text style={styles.groupOptionSub}>
                    {g.memberCount ?? 0} membros · {formatCurrency(g.totalExpense ?? 0)}
                  </Text>
                </View>
                <ChevronRight size={16} color="#9ca3af" />
              </TouchableOpacity>
            ))
          )}

          <Button
            title={loading ? 'Calculando...' : 'Calcular Rateio'}
            onPress={calcular}
            disabled={!grupoId || loading}
            style={{ marginTop: 12 }}
          />
        </Card>

        {mensagem ? (
          <Card style={{ marginTop: 4 }}>
            <Text style={{ fontSize: 14, color: colors.text.secondary, textAlign: 'center' }}>{mensagem}</Text>
          </Card>
        ) : null}

        {saldos.length > 0 && (
          <View style={{ marginTop: 4 }}>
            <Text style={styles.resultTitle}>Resultado do Rateio</Text>
            {saldos.map(s => {
              const uid = s.UsuarioId ?? s.usuarioId;
              const saldo = s.Saldo ?? s.saldo;
              const nome = nomesPorUsuario[uid] ?? 'Usuário';
              const positivo = saldo >= 0;
              return (
                <Card key={uid} style={[styles.saldoCard, { borderLeftColor: positivo ? '#10b981' : '#ef4444' }]}>
                  <View style={{ flexDirection: 'row', justifyContent: 'space-between', alignItems: 'center' }}>
                    <Text style={styles.saldoNome} numberOfLines={1}>{nome}</Text>
                    <View>
                      <Text style={[styles.saldoLabel, { color: positivo ? '#10b981' : '#ef4444' }]}>
                        {positivo ? 'a receber' : 'a pagar'}
                      </Text>
                      <Text style={[styles.saldoValor, { color: positivo ? '#059669' : '#dc2626' }]}>
                        {formatCurrency(Math.abs(saldo))}
                      </Text>
                    </View>
                  </View>
                </Card>
              );
            })}
          </View>
        )}
      </ScrollView>
    </SafeAreaView>
  );
}

const styles = StyleSheet.create({
  header: { paddingHorizontal: 16, paddingTop: 20, paddingBottom: 24 },
  headerTitle: { color: '#fff', fontSize: 20, fontWeight: '700' },
  headerSub: { color: '#d1fae5', fontSize: 13, marginTop: 4 },
  planCard: { marginBottom: 16, borderWidth: 1, borderColor: '#ede9fe' },
  rateioCard: { marginBottom: 12 },
  sectionHeader: { flexDirection: 'row', alignItems: 'center', gap: 8, marginBottom: 4 },
  sectionTitle: { fontSize: 16, fontWeight: '700', color: '#7c3aed' },
  sectionSub: { fontSize: 13, color: '#6b7280', marginBottom: 14, lineHeight: 18 },
  fieldLabel: { fontSize: 13, fontWeight: '600', color: '#374151', marginBottom: 6, marginTop: 10 },
  fieldHint: { fontSize: 11, color: '#9ca3af', marginBottom: 6, marginTop: -2 },
  input: {
    borderWidth: 1, borderColor: '#e5e7eb', borderRadius: 10,
    padding: 12, fontSize: 14, color: '#374151', backgroundColor: '#fafafa',
  },
  inputLocked: {
    backgroundColor: '#f3f4f6', color: '#6b7280',
  },
  groupOption: {
    flexDirection: 'row', alignItems: 'center', gap: 10,
    paddingVertical: 10, borderBottomWidth: 1, borderBottomColor: '#f3f4f6',
  },
  radio: { width: 18, height: 18, borderRadius: 9, borderWidth: 2, borderColor: '#d1d5db' },
  radioActive: { borderColor: '#059669', backgroundColor: '#059669' },
  groupOptionName: { fontSize: 14, fontWeight: '600', color: '#374151' },
  groupOptionSub: { fontSize: 12, color: '#6b7280' },
  planResult: {
    marginTop: 14, backgroundColor: '#f5f3ff', borderRadius: 10,
    padding: 14, borderLeftWidth: 3, borderLeftColor: '#8b5cf6',
  },
  planResultHeader: { flexDirection: 'row', alignItems: 'center', gap: 6, marginBottom: 8 },
  planResultTitle: { fontSize: 13, fontWeight: '700', color: '#7c3aed' },
  planResultText: { fontSize: 13, color: '#374151', lineHeight: 21 },
  resultTitle: { fontSize: 16, fontWeight: '700', color: '#374151', marginBottom: 10 },
  saldoCard: { marginBottom: 8, borderLeftWidth: 4 },
  saldoNome: { fontSize: 15, fontWeight: '600', color: '#374151', flex: 1, marginRight: 12 },
  saldoLabel: { fontSize: 11, fontWeight: '600', textAlign: 'right' },
  saldoValor: { fontSize: 18, fontWeight: '700', textAlign: 'right' },
});
