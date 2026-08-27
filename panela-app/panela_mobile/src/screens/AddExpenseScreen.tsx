import React, { useEffect, useState } from 'react';
import { View, Text, TouchableOpacity, ScrollView, StyleSheet, KeyboardAvoidingView, Platform } from 'react-native';
import { SafeAreaView } from 'react-native-safe-area-context';
import { LinearGradient } from 'expo-linear-gradient';
import { colors } from '../constants/colors';
import Input from '../components/Input';
import Button from '../components/Button';
import { api } from '../services/api';
import { useRoute, useNavigation, useFocusEffect } from '@react-navigation/native';
import { useAuthStore } from '../store/auth';
import { useGroupsStore } from '../store/groups';
import SuccessCheck from '../components/SuccessCheck';
import { useToast } from '../hooks/useToast';
import { ArrowLeft, Equal, Percent, Coins, Receipt, Check } from 'lucide-react-native';
import PanelaLoader from '../components/PanelaLoader';

const SPLIT_MODES = [
  { key: 'equal', label: 'Igual', icon: Equal },
  { key: 'percentage', label: '% por membro', icon: Percent },
  { key: 'fixed', label: 'Valor fixo', icon: Coins },
] as const;

export default function AddExpenseScreen(){
  const route: any = useRoute(); const nav: any = useNavigation();
  const { groupId } = route.params;
  const { user } = useAuthStore();
  const { fetchGroups } = useGroupsStore.getState() as any;
  const { showToast, ToastContainer } = useToast();
  const [descricao, setDescricao] = useState(''); const [valor, setValor] = useState('');
  const [members, setMembers] = useState<any[]>([]);
  const [mode, setMode] = useState<'equal'|'percentage'|'fixed'>('equal');
  const [percentages, setPercentages] = useState<Record<string, string>>({});
  const [fixedValues, setFixedValues] = useState<Record<string, string>>({});
  const [showSuccess, setShowSuccess] = useState(false);
  const [saving, setSaving] = useState(false);
  const [loadingMembers, setLoadingMembers] = useState(true);

  useEffect(() => {
    (async () => {
      try{
        const r = await api.get(`/groups/${groupId}/members`);
        setMembers(r.data);
      } catch(e){ } finally {
        setLoadingMembers(false);
      }
    })();
  }, [groupId]);
  useFocusEffect(
    React.useCallback(() => {
      (async () => {
        try{
          const r = await api.get(`/groups/${groupId}/members`);
          setMembers(r.data);
        } catch(e){ }
      })();
      return () => {};
    }, [groupId])
  );

  const total = parseFloat(valor.replace(',', '.') || '0');

  const somaPercent = members.reduce((acc, m) => acc + (parseFloat(percentages[m.UserId ?? m.userId] || '0') || 0), 0);
  const somaFixed = members.reduce((acc, m) => acc + (parseFloat(fixedValues[m.UserId ?? m.userId] || '0') || 0), 0);

  const salvar = async () => {
    if (!descricao.trim()) { showToast('Descrição obrigatória', 'warning'); return; }
    if (!(total > 0)) { showToast('Informe um valor válido', 'warning'); return; }
    const body: any = { groupId, descricao, valor: total, pagadorNome: user?.nome };
    if (mode === 'equal'){
      const cota = total / Math.max(members.length, 1);
      body.splits = members.map((m: any) => ({ userId: m.UserId ?? m.userId, mode: 'Equal', shareValue: Number(cota.toFixed(2)) }));
    } else if (mode === 'percentage'){
      if (Math.round(somaPercent) !== 100) { showToast('Percentuais devem somar 100%', 'warning'); return; }
      body.splits = members.map((m: any) => {
        const p = parseFloat(percentages[m.UserId ?? m.userId] || '0');
        const share = (total * p) / 100;
        return { userId: m.UserId ?? m.userId, mode: 'Percentage', shareValue: Number(share.toFixed(2)) };
      });
    } else {
      if (Number(somaFixed.toFixed(2)) !== Number(total.toFixed(2))) { showToast('Soma dos valores deve igualar o total', 'warning'); return; }
      body.splits = members.map((m: any) => {
        const v = parseFloat(fixedValues[m.UserId ?? m.userId] || '0');
        return { userId: m.UserId ?? m.userId, mode: 'FixedAmount', shareValue: Number(v.toFixed(2)) };
      });
    }
    try {
      setSaving(true);
      await api.post('/expenses', body);
      try { await fetchGroups(); } catch {}
      showToast('Despesa salva com sucesso!', 'success');
      setShowSuccess(true);
      setTimeout(() => {
        setShowSuccess(false);
        nav.navigate('Grupo', { id: groupId });
      }, 1000);
    } catch(err: any) {
      showToast(err?.response?.data?.message || 'Erro ao salvar despesa', 'error');
    } finally {
      setSaving(false);
    }
  };

  const emerald = ['#059669', '#16a34a'] as const;

  return (
    <SafeAreaView style={styles.container} edges={['top']}>
      <LinearGradient colors={emerald} start={{ x: 0, y: 0 }} end={{ x: 1, y: 1 }} style={styles.header}>
        <View style={styles.headerRow}>
          <TouchableOpacity onPress={() => nav.goBack()} style={styles.backButton} hitSlop={{ top: 10, bottom: 10, left: 10, right: 10 }}>
            <ArrowLeft size={20} color="#fff" />
          </TouchableOpacity>
          <View>
            <Text style={styles.headerTitle}>Nova Despesa</Text>
            <Text style={styles.headerSubtitle}>Registre e divida um gasto do grupo</Text>
          </View>
        </View>
      </LinearGradient>

      <KeyboardAvoidingView style={{ flex: 1 }} behavior={Platform.OS === 'ios' ? 'padding' : undefined}>
        <ScrollView contentContainerStyle={styles.scrollContent} keyboardShouldPersistTaps="handled">
          <View style={styles.card}>
            <View style={styles.cardTitleRow}>
              <Receipt size={16} color={colors.text.secondary} />
              <Text style={styles.cardTitle}>Detalhes</Text>
            </View>
            <Input label="Descrição" value={descricao} onChangeText={setDescricao} placeholder="Ex.: Carnes para o churrasco" />
            <Input label="Valor total (R$)" value={valor} onChangeText={setValor} placeholder="0,00" keyboardType="decimal-pad" />
          </View>

          <View style={styles.card}>
            <Text style={styles.cardTitle}>Como dividir?</Text>
            {loadingMembers ? (
              <View style={{ paddingVertical: 16 }}>
                <PanelaLoader size={48} label="Carregando membros..." />
              </View>
            ) : (
            <>
            <View style={styles.modeRow}>
              {SPLIT_MODES.map((opt) => {
                const active = mode === opt.key;
                return (
                  <TouchableOpacity
                    key={opt.key}
                    onPress={() => setMode(opt.key)}
                    style={[styles.modeChip, active && styles.modeChipActive]}
                    activeOpacity={0.8}
                  >
                    <opt.icon size={16} color={active ? '#fff' : colors.text.secondary} />
                    <Text style={[styles.modeChipText, active && styles.modeChipTextActive]}>{opt.label}</Text>
                  </TouchableOpacity>
                );
              })}
            </View>

            {mode === 'equal' && (
              <View style={styles.equalPreview}>
                <Text style={styles.equalPreviewText}>
                  Cada um dos {members.length || 0} membro(s) paga{' '}
                  <Text style={{ fontWeight: '700', color: colors.primary.main }}>
                    R$ {(total / Math.max(members.length, 1) || 0).toFixed(2).replace('.', ',')}
                  </Text>
                </Text>
              </View>
            )}

            {mode === 'percentage' && (
              <View>
                {members.map((m: any) => (
                  <View key={m.UserId ?? m.userId} style={styles.splitRow}>
                    <View style={styles.splitAvatar}>
                      <Text style={styles.splitAvatarText}>{String(m.Nome ?? m.nome ?? '?').charAt(0).toUpperCase()}</Text>
                    </View>
                    <Text style={styles.splitName} numberOfLines={1}>{m.Nome ?? m.nome}</Text>
                    <View style={styles.splitInputWrap}>
                      <Input value={percentages[m.UserId ?? m.userId] || ''} onChangeText={(t) => setPercentages(p => ({ ...p, [m.UserId ?? m.userId]: t }))} placeholder="%" keyboardType="decimal-pad" style={styles.splitInput} />
                    </View>
                  </View>
                ))}
                <View style={[styles.sumBadge, Math.round(somaPercent) === 100 ? styles.sumBadgeOk : styles.sumBadgeWarn]}>
                  {Math.round(somaPercent) === 100 && <Check size={14} color="#059669" />}
                  <Text style={[styles.sumBadgeText, Math.round(somaPercent) === 100 ? styles.sumBadgeTextOk : styles.sumBadgeTextWarn]}>
                    Total: {somaPercent.toFixed(0)}% {Math.round(somaPercent) === 100 ? '' : '(precisa somar 100%)'}
                  </Text>
                </View>
              </View>
            )}

            {mode === 'fixed' && (
              <View>
                {members.map((m: any) => (
                  <View key={m.UserId ?? m.userId} style={styles.splitRow}>
                    <View style={styles.splitAvatar}>
                      <Text style={styles.splitAvatarText}>{String(m.Nome ?? m.nome ?? '?').charAt(0).toUpperCase()}</Text>
                    </View>
                    <Text style={styles.splitName} numberOfLines={1}>{m.Nome ?? m.nome}</Text>
                    <View style={styles.splitInputWrap}>
                      <Input value={fixedValues[m.UserId ?? m.userId] || ''} onChangeText={(t) => setFixedValues(p => ({ ...p, [m.UserId ?? m.userId]: t }))} placeholder="R$" keyboardType="decimal-pad" style={styles.splitInput} />
                    </View>
                  </View>
                ))}
                <View style={[styles.sumBadge, Number(somaFixed.toFixed(2)) === Number(total.toFixed(2)) && total > 0 ? styles.sumBadgeOk : styles.sumBadgeWarn]}>
                  {Number(somaFixed.toFixed(2)) === Number(total.toFixed(2)) && total > 0 && <Check size={14} color="#059669" />}
                  <Text style={[styles.sumBadgeText, Number(somaFixed.toFixed(2)) === Number(total.toFixed(2)) && total > 0 ? styles.sumBadgeTextOk : styles.sumBadgeTextWarn]}>
                    Total: R$ {somaFixed.toFixed(2).replace('.', ',')} de R$ {total.toFixed(2).replace('.', ',')}
                  </Text>
                </View>
              </View>
            )}
            </>
            )}
          </View>

          <Button title={saving ? 'Salvando...' : 'Salvar Despesa'} onPress={salvar} disabled={saving} style={{ marginTop: 4 }} />
        </ScrollView>
      </KeyboardAvoidingView>

      {showSuccess ? (
        <View style={styles.successOverlay}>
          <SuccessCheck />
        </View>
      ) : null}
      <ToastContainer />
    </SafeAreaView>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1, backgroundColor: colors.background.primary },
  header: { paddingHorizontal: 16, paddingTop: 12, paddingBottom: 20 },
  headerRow: { flexDirection: 'row', alignItems: 'center', gap: 12 },
  backButton: { width: 36, height: 36, borderRadius: 18, backgroundColor: 'rgba(255,255,255,0.2)', alignItems: 'center', justifyContent: 'center' },
  headerTitle: { color: '#fff', fontSize: 20, fontWeight: '700' },
  headerSubtitle: { color: '#d1fae5', fontSize: 12, marginTop: 2 },
  scrollContent: { padding: 16, paddingBottom: 32 },
  card: {
    backgroundColor: '#fff',
    borderRadius: 16,
    padding: 16,
    marginBottom: 16,
    shadowColor: '#000',
    shadowOpacity: 0.06,
    shadowRadius: 10,
    shadowOffset: { width: 0, height: 3 },
    elevation: 2,
  },
  cardTitleRow: { flexDirection: 'row', alignItems: 'center', gap: 6, marginBottom: 4 },
  cardTitle: { fontSize: 15, fontWeight: '700', color: colors.text.primary, marginBottom: 8 },
  modeRow: { flexDirection: 'row', flexWrap: 'wrap', gap: 8, marginBottom: 14 },
  modeChip: {
    flexDirection: 'row', alignItems: 'center', gap: 6,
    paddingVertical: 9, paddingHorizontal: 14, borderRadius: 999,
    backgroundColor: '#f3f4f6', borderWidth: 1, borderColor: '#e5e7eb',
  },
  modeChipActive: { backgroundColor: colors.primary.main, borderColor: colors.primary.main },
  modeChipText: { fontSize: 13, fontWeight: '600', color: colors.text.secondary },
  modeChipTextActive: { color: '#fff' },
  equalPreview: { backgroundColor: '#f0fdf4', borderRadius: 12, padding: 14, borderWidth: 1, borderColor: '#bbf7d0' },
  equalPreviewText: { fontSize: 14, color: colors.text.primary, lineHeight: 20 },
  splitRow: { flexDirection: 'row', alignItems: 'center', marginBottom: 10, gap: 10 },
  splitAvatar: { width: 32, height: 32, borderRadius: 16, backgroundColor: colors.primary.main, alignItems: 'center', justifyContent: 'center' },
  splitAvatarText: { color: '#fff', fontSize: 13, fontWeight: '700' },
  splitName: { flex: 1, fontSize: 14, color: colors.text.primary, fontWeight: '500' },
  splitInputWrap: { width: 100 },
  splitInput: { height: 42, paddingVertical: 0 },
  sumBadge: { flexDirection: 'row', alignItems: 'center', gap: 6, borderRadius: 10, paddingVertical: 8, paddingHorizontal: 12, marginTop: 4 },
  sumBadgeOk: { backgroundColor: '#ecfdf5', borderWidth: 1, borderColor: '#a7f3d0' },
  sumBadgeWarn: { backgroundColor: '#fffbeb', borderWidth: 1, borderColor: '#fde68a' },
  sumBadgeText: { fontSize: 13, fontWeight: '600' },
  sumBadgeTextOk: { color: '#059669' },
  sumBadgeTextWarn: { color: '#b45309' },
  successOverlay: { position: 'absolute', left: 0, right: 0, top: 0, bottom: 0, alignItems: 'center', justifyContent: 'center', backgroundColor: 'rgba(0,0,0,0.15)' },
});
