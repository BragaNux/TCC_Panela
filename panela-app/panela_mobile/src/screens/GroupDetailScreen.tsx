import React, { useEffect, useState, useRef } from 'react';
import {
  View,
  Text,
  StyleSheet,
  ScrollView,
  TouchableOpacity,
  Modal,
  RefreshControl,
  Alert,
  TextInput,
  Dimensions,
  NativeSyntheticEvent,
  NativeScrollEvent,
} from 'react-native';
import { LinearGradient } from 'expo-linear-gradient';
import { useRoute, useNavigation } from '@react-navigation/native';
import { SafeAreaView } from 'react-native-safe-area-context';
import { StatusBadge } from '../components/StatusBadge';
import Button from '../components/Button';
import { Card } from '../components/Card';
import { api } from '../services/api';
import { API_URL } from '../config/api';
import { colors } from '../constants/colors';
import { formatCurrency } from '../utils/formatters';
import {
  Users, Plus, DollarSign, Lock, ArrowLeft, Download,
  Sparkles, Trash2, Eye, Info, Settings, Wallet, Calendar, Pencil,
  CreditCard, QrCode, TrendingDown, TrendingUp,
} from 'lucide-react-native';
import { Swipeable } from 'react-native-gesture-handler';
import * as FileSystem from 'expo-file-system/legacy';
import * as Sharing from 'expo-sharing';
import * as Clipboard from 'expo-clipboard';
import { useAuthStore } from '../store/auth';
import { useToast } from '../hooks/useToast';
import PanelaLoader from '../components/PanelaLoader';
import AiResultCard from '../components/AiResultCard';
import { gerarPixCopiaECola } from '../utils/pix';

interface Member {
  id: string;
  nome: string;
  email: string;
  chavePix?: string;
}

interface Expense {
  id: string;
  descricao: string;
  valor: number;
  pagadorId: string;
  pagadorNome: string;
  data: string;
  participantesCount: number;
}

interface Group {
  id: string;
  nome: string;
  descricao?: string;
  finalizado: boolean;
  finalizadoEm?: string;
  membros: string[];
  criadoPor: string;
  criadoEm: string;
}

const SCREEN_WIDTH = Dimensions.get('window').width;

const TABS = [
  { key: 'info', label: 'Visão Geral', icon: Info },
  { key: 'membros', label: 'Membros', icon: Users },
  { key: 'despesas', label: 'Despesas', icon: DollarSign },
  { key: 'pagamentos', label: 'Pagamentos', icon: CreditCard },
  { key: 'resumo', label: 'Resumo', icon: Wallet },
  { key: 'config', label: 'Config', icon: Settings },
];

export default function GroupDetailScreen() {
  const route = useRoute();
  const navigation = useNavigation<any>();
  const { id } = route.params as { id: string };

  const [group, setGroup] = useState<Group | null>(null);
  const [members, setMembers] = useState<Member[]>([]);
  const [expenses, setExpenses] = useState<Expense[]>([]);
  const [refreshing, setRefreshing] = useState(false);

  const [aiLoading, setAiLoading] = useState(false);
  const [aiSummary, setAiSummary] = useState<string | null>(null);
  const [pdfLoading, setPdfLoading] = useState(false);

  const [planLoading, setPlanLoading] = useState(false);
  const [planResult, setPlanResult] = useState<string | null>(null);
  const [planDescription, setPlanDescription] = useState('');
  const [planNumPessoas, setPlanNumPessoas] = useState('');

  const [showFinalizeDialog, setShowFinalizeDialog] = useState(false);
  const [finalizeLoading, setFinalizeLoading] = useState(false);
  const [showDeleteDialog, setShowDeleteDialog] = useState(false);
  const [expenseToDelete, setExpenseToDelete] = useState<Expense | null>(null);
  const [deletingExpense, setDeletingExpense] = useState(false);
  const [showEditDescDialog, setShowEditDescDialog] = useState(false);
  const [editDescValue, setEditDescValue] = useState('');
  const [savingDesc, setSavingDesc] = useState(false);

  const [transacoes, setTransacoes] = useState<any[]>([]);
  const [loadingTransacoes, setLoadingTransacoes] = useState(true);
  const [paidSet, setPaidSet] = useState<Record<string, boolean>>({});
  const [receivedSet, setReceivedSet] = useState<Record<string, boolean>>({});
  const { showToast, ToastContainer } = useToast();

  const [activeTab, setActiveTab] = useState(0);
  const pagerRef = useRef<ScrollView>(null);

  const goToTab = (index: number) => {
    pagerRef.current?.scrollTo({ x: index * SCREEN_WIDTH, animated: true });
    setActiveTab(index);
  };

  const onPagerScrollEnd = (e: NativeSyntheticEvent<NativeScrollEvent>) => {
    const index = Math.round(e.nativeEvent.contentOffset.x / SCREEN_WIDTH);
    setActiveTab(index);
  };

  const loadGroupData = async () => {
    try {
      const [groupRes, membersRes, expensesRes] = await Promise.all([
        api.get(`/groups/${id}`),
        api.get(`/groups/${id}/members`),
        api.get(`/expenses/group/${id}`),
      ]);

      setGroup(groupRes.data);
      const mappedMembers: Member[] = (membersRes.data as any[]).map((m: any) => ({
        id: m.userId,
        nome: m.nome,
        email: m.email,
        chavePix: m.chavePix,
      }));
      setMembers(mappedMembers);
      const mappedExpenses: Expense[] = expensesRes.data.map((e: any) => ({
        id: e.id,
        descricao: e.descricao,
        valor: e.amount,
        pagadorId: e.payerId,
        pagadorNome: e.pagadorNome,
        data: e.date,
        participantesCount: e.participantesCount ?? 0,
      }));
      setExpenses(mappedExpenses);

      try {
        const summaryRes = await api.get(`/reports/group/${id}/summary`);
        const tx = Array.isArray(summaryRes.data?.TransacoesSimplificadas) ? summaryRes.data.TransacoesSimplificadas : [];
        setTransacoes(tx);
      } catch {
        setTransacoes([]);
      } finally {
        setLoadingTransacoes(false);
      }
    } catch {
      showToast('Não foi possível carregar os dados do grupo', 'error');
    }
  };

  useEffect(() => { loadGroupData(); }, [id]);
  useEffect(() => {
    const unsub = navigation.addListener('focus', () => loadGroupData());
    return unsub;
  }, [navigation, id]);

  const onRefresh = async () => {
    setRefreshing(true);
    await loadGroupData();
    setRefreshing(false);
  };

  const { user: currentUser } = useAuthStore();
  const meId = String(currentUser?.id ?? '');
  const devoPagar = transacoes.filter(t => String(t.DevedorId ?? t.devedorId) === meId);
  const vouReceber = transacoes.filter(t => String(t.CredorId ?? t.credorId) === meId);
  const getMemberById = (uid: string) => members.find(m => m.id === uid);
  const togglePaid = (key: string) => setPaidSet(prev => ({ ...prev, [key]: !prev[key] }));
  const toggleReceived = (key: string) => setReceivedSet(prev => ({ ...prev, [key]: !prev[key] }));

  const pagarComPix = async (chave: string, nomeRecebedor: string, valor: number) => {
    const payload = gerarPixCopiaECola({
      chave,
      nomeRecebedor,
      valor,
      identificador: String(id).replace(/-/g, '').slice(0, 25),
    });
    await Clipboard.setStringAsync(payload);
    Alert.alert(
      'Código Pix copiado!',
      `Abra o app do seu banco (Nubank, Inter, BB...), escolha "Pix Copia e Cola" e cole o código para pagar ${formatCurrency(valor)} para ${nomeRecebedor}.`
    );
  };

  const openEditDescricao = () => {
    setEditDescValue(group?.descricao || '');
    setShowEditDescDialog(true);
  };

  const handleSaveDescricao = async () => {
    if (!group) return;
    try {
      setSavingDesc(true);
      await api.put(`/groups/${id}`, { nome: group.nome, descricao: editDescValue.trim() });
      setShowEditDescDialog(false);
      showToast('Descrição atualizada!', 'success');
      await loadGroupData();
    } catch {
      showToast('Erro ao atualizar descrição', 'error');
    } finally {
      setSavingDesc(false);
    }
  };

  const handleFinalizeGroup = () => {
    if (expenses.length === 0) {
      showToast('Adicione pelo menos uma despesa antes de finalizar o grupo.', 'warning');
      return;
    }
    setShowFinalizeDialog(true);
  };

  const handleGeneratePdf = async () => {
    setPdfLoading(true);
    try {
      const { token } = useAuthStore.getState();
      const url = `${API_URL}/reports/group/${id}/pdf`;
      const FS: any = FileSystem as any;
      const baseDir = FS.cacheDirectory || FS.documentDirectory || '';
      const fileUri = `${baseDir}relatorio-grupo-${id}.pdf`;
      const headers: any = { Accept: 'application/pdf' };
      if (token) headers.Authorization = `Bearer ${token}`;
      const download = await FileSystem.downloadAsync(url, fileUri, { headers });
      if ((download as any).status >= 400)
        throw new Error(`Falha ao baixar PDF (status ${(download as any).status})`);
      const canShare = await Sharing.isAvailableAsync();
      if (canShare) await Sharing.shareAsync(download.uri);
      else Alert.alert('PDF salvo', `Arquivo: ${download.uri}`);
      showToast('PDF gerado com sucesso!', 'success');
    } catch (error) {
      showToast(`Não foi possível gerar o PDF: ${(error as any)?.message || ''}`, 'error');
    } finally {
      setPdfLoading(false);
    }
  };

  const handleAiSummary = async () => {
    setAiLoading(true);
    try {
      const res = await api.get(`/ai/group/${id}/summary`);
      setAiSummary(res.data?.summary || '');
      showToast('Resumo de IA gerado!', 'success');
    } catch {
      showToast('Não foi possível gerar o resumo por IA', 'error');
    } finally {
      setAiLoading(false);
    }
  };

  const handlePlanEvent = async () => {
    if (!planDescription.trim()) {
      showToast('Descreva o evento para o planejamento', 'warning');
      return;
    }
    setPlanLoading(true);
    try {
      const res = await api.post(`/ai/group/${id}/plan`, {
        descricaoEvento: planDescription.trim(),
        numeroPessoas: planNumPessoas ? parseInt(planNumPessoas, 10) : members.length || undefined,
        contextoAdicional: null,
      });
      setPlanResult(res.data?.plan || '');
    } catch {
      showToast('Não foi possível gerar o planejamento por IA', 'error');
    } finally {
      setPlanLoading(false);
    }
  };

  if (!group) {
    return (
      <View style={styles.loadingContainer}>
        <PanelaLoader size={80} label="Carregando grupo..." />
      </View>
    );
  }

  const totalGasto = expenses.reduce((sum, e) => sum + e.valor, 0);

  return (
    <SafeAreaView style={styles.container} edges={['top']}>
      <ToastContainer />

      <LinearGradient colors={['#059669', '#16a34a']} style={styles.header}>
        <View style={styles.headerContent}>
          <View style={styles.headerTopRow}>
            <TouchableOpacity
              style={styles.backButton}
              onPress={() => navigation.goBack()}
              hitSlop={{ top: 10, bottom: 10, left: 10, right: 10 }}
            >
              <ArrowLeft size={20} color="#ffffff" />
            </TouchableOpacity>
            <View style={styles.headerTitleBlock}>
              <Text style={styles.headerTitle} numberOfLines={1} ellipsizeMode="tail">
                {group.nome}
              </Text>
              <Text style={styles.headerSubtitle}>
                {group.finalizado ? 'Grupo Finalizado' : 'Grupo Ativo'} · {formatCurrency(totalGasto)}
              </Text>
            </View>
            <StatusBadge status={group.finalizado ? 'finalized' : 'active'} />
          </View>
        </View>

        <View style={styles.tabBar}>
          {TABS.map((tab, index) => {
            const isActive = activeTab === index;
            return (
              <TouchableOpacity
                key={tab.key}
                style={[styles.tabItem, isActive && styles.tabItemActive]}
                onPress={() => goToTab(index)}
              >
                <tab.icon size={15} color={isActive ? '#059669' : 'rgba(255,255,255,0.85)'} />
                <Text style={[styles.tabLabel, isActive && styles.tabLabelActive]} numberOfLines={1}>
                  {tab.label}
                </Text>
              </TouchableOpacity>
            );
          })}
        </View>
      </LinearGradient>

      <ScrollView
        ref={pagerRef}
        horizontal
        pagingEnabled
        showsHorizontalScrollIndicator={false}
        onMomentumScrollEnd={onPagerScrollEnd}
        scrollEventThrottle={16}
      >
        {/* Página 1: Visão Geral */}
        <ScrollView
          style={{ width: SCREEN_WIDTH }}
          contentContainerStyle={styles.pageContent}
          refreshControl={<RefreshControl refreshing={refreshing} onRefresh={onRefresh} colors={['#059669']} />}
        >
          <Card style={styles.groupInfoCard}>
            {!group.finalizado && (
              <TouchableOpacity onPress={openEditDescricao} style={styles.descEditRow} activeOpacity={0.7}>
                <View style={{ flex: 1 }}>
                  <Text style={styles.infoLabel}>Descrição</Text>
                  {group.descricao ? (
                    <Text style={[styles.infoValue, { textAlign: 'left', marginTop: 4 }]} numberOfLines={4}>{group.descricao}</Text>
                  ) : (
                    <Text style={styles.descEmptyHint}>
                      Toque para adicionar uma descrição. Quanto mais detalhes, melhor a IA consegue ajudar (ex.: quantidade de pessoas, prazo, objetivo).
                    </Text>
                  )}
                </View>
                <Pencil size={16} color={colors.text.muted} style={{ marginLeft: 8, marginTop: 2 }} />
              </TouchableOpacity>
            )}
            {group.finalizado && group.descricao ? (
              <View style={styles.infoRow}>
                <Text style={styles.infoLabel}>Descrição</Text>
                <Text style={styles.infoValue} numberOfLines={3}>{group.descricao}</Text>
              </View>
            ) : null}
            <View style={styles.infoRow}>
              <Text style={styles.infoLabel}>Criado em</Text>
              <Text style={styles.infoValue}>{new Date(group.criadoEm).toLocaleDateString('pt-BR')}</Text>
            </View>
            {group.finalizadoEm && (
              <View style={styles.infoRow}>
                <Text style={styles.infoLabel}>Finalizado em</Text>
                <Text style={styles.infoValue}>{new Date(group.finalizadoEm).toLocaleDateString('pt-BR')}</Text>
              </View>
            )}
            <View style={styles.infoRow}>
              <Text style={styles.infoLabel}>Total gasto</Text>
              <Text style={[styles.infoValue, { color: colors.primary.main }]}>{formatCurrency(totalGasto)}</Text>
            </View>
            <View style={styles.infoRow}>
              <Text style={styles.infoLabel}>Membros</Text>
              <Text style={styles.infoValue}>{members.length}</Text>
            </View>
          </Card>

          {!group.finalizado && (
            <Card style={styles.planCard}>
              <View style={styles.planHeader}>
                <Sparkles size={18} color="#8b5cf6" />
                <Text style={styles.planTitle}>Planejar Evento com IA</Text>
              </View>
              <Text style={styles.planSubtitle}>
                Descreva o evento e a IA vai sugerir quantidades, custos e organização.
              </Text>
              <TextInput
                style={styles.planInput}
                placeholder="Ex: churrasco no fim de semana, festa de aniversário..."
                placeholderTextColor="#9ca3af"
                value={planDescription}
                onChangeText={setPlanDescription}
                multiline
                numberOfLines={2}
              />
              <TextInput
                style={[styles.planInput, { marginTop: 8 }]}
                placeholder={`Nº de pessoas (padrão: ${members.length} membros)`}
                placeholderTextColor="#9ca3af"
                value={planNumPessoas}
                onChangeText={setPlanNumPessoas}
                keyboardType="number-pad"
              />
              <Button
                title={planLoading ? 'Gerando plano...' : 'Gerar Planejamento'}
                onPress={handlePlanEvent}
                disabled={planLoading || !planDescription.trim()}
                style={{ marginTop: 12 }}
                icon={<Sparkles size={16} color="#fff" />}
              />
              {planResult ? (
                <AiResultCard title="Plano gerado pela IA" content={planResult} />
              ) : null}
            </Card>
          )}
        </ScrollView>

        {/* Página 2: Membros */}
        <ScrollView
          style={{ width: SCREEN_WIDTH }}
          contentContainerStyle={styles.pageContent}
          refreshControl={<RefreshControl refreshing={refreshing} onRefresh={onRefresh} colors={['#059669']} />}
        >
          <View style={styles.sectionHeader}>
            <Users size={18} color="#374151" />
            <Text style={styles.sectionTitle}>Membros ({members.length})</Text>
          </View>
          {members.map((member) => (
            <Card key={member.id} style={styles.memberCard}>
              <View style={styles.memberInfo}>
                <View style={styles.memberAvatar}>
                  <Text style={styles.memberAvatarText}>{member.nome.charAt(0).toUpperCase()}</Text>
                </View>
                <View style={styles.memberDetails}>
                  <Text style={styles.memberName} numberOfLines={1}>{member.nome}</Text>
                  <Text style={styles.memberEmail} numberOfLines={1}>{member.email}</Text>
                  {member.chavePix ? (
                    <Text style={styles.memberPix} numberOfLines={1}>PIX: {member.chavePix}</Text>
                  ) : null}
                </View>
              </View>
            </Card>
          ))}
          {!group.finalizado && (
            <Button
              title="Convidar Membro"
              onPress={() => navigation.navigate('Membro', { groupId: id })}
              style={styles.addButton}
              icon={<Plus size={18} color="#ffffff" />}
            />
          )}
        </ScrollView>

        {/* Página 3: Despesas */}
        <ScrollView
          style={{ width: SCREEN_WIDTH }}
          contentContainerStyle={styles.pageContent}
          refreshControl={<RefreshControl refreshing={refreshing} onRefresh={onRefresh} colors={['#059669']} />}
        >
          <View style={styles.sectionHeader}>
            <DollarSign size={18} color="#374151" />
            <Text style={styles.sectionTitle}>Despesas ({expenses.length})</Text>
          </View>
          {expenses.map((expense) => (
            <Swipeable
              key={expense.id}
              renderRightActions={() => (
                <View style={styles.swipeActions}>
                  <TouchableOpacity
                    style={styles.swipeOpenButton}
                    onPress={() => navigation.navigate('DespesaDetalhe', { expense, finalizado: group.finalizado })}
                  >
                    <Eye size={16} color="#fff" />
                    <Text style={styles.swipeButtonText}>Abrir</Text>
                  </TouchableOpacity>
                  {!group.finalizado && (
                    <TouchableOpacity
                      style={styles.swipeDeleteButton}
                      onPress={() => { setExpenseToDelete(expense); setShowDeleteDialog(true); }}
                    >
                      <Trash2 size={16} color="#fff" />
                      <Text style={styles.swipeButtonText}>Excluir</Text>
                    </TouchableOpacity>
                  )}
                </View>
              )}
            >
              <TouchableOpacity
                activeOpacity={0.85}
                onPress={() => navigation.navigate('DespesaDetalhe', { expense, finalizado: group.finalizado })}
              >
                <Card style={styles.expenseCard}>
                  <View style={styles.expenseHeader}>
                    <Text style={styles.expenseDescription} numberOfLines={1} ellipsizeMode="tail">
                      {expense.descricao}
                    </Text>
                    <Text style={styles.expenseAmount}>{formatCurrency(expense.valor)}</Text>
                  </View>
                  <View style={styles.expenseDetails}>
                    <Text style={styles.expenseDetail} numberOfLines={1}>
                      Pago por: {expense.pagadorNome}
                    </Text>
                    <Text style={styles.expenseDetail}>
                      {new Date(expense.data).toLocaleDateString('pt-BR')} · {expense.participantesCount} pessoa(s)
                    </Text>
                  </View>
                </Card>
              </TouchableOpacity>
            </Swipeable>
          ))}
          {!group.finalizado && (
            <Button
              title="Adicionar Despesa"
              onPress={() => navigation.navigate('Despesa', { groupId: id })}
              style={styles.addButton}
              icon={<Plus size={18} color="#ffffff" />}
            />
          )}
        </ScrollView>

        {/* Página 4: Pagamentos */}
        <ScrollView
          style={{ width: SCREEN_WIDTH }}
          contentContainerStyle={styles.pageContent}
          refreshControl={<RefreshControl refreshing={refreshing} onRefresh={onRefresh} colors={['#059669']} />}
        >
          <View style={styles.sectionHeader}>
            <CreditCard size={18} color="#374151" />
            <Text style={styles.sectionTitle}>Pagamentos</Text>
          </View>

          {loadingTransacoes ? (
            <View style={{ paddingVertical: 24 }}>
              <PanelaLoader size={56} label="Carregando pagamentos..." />
            </View>
          ) : (
            <>
              <View style={styles.balanceSummaryRow}>
                <View style={[styles.balanceBox, { backgroundColor: '#fef2f2', borderColor: '#fecaca' }]}>
                  <TrendingDown size={18} color="#dc2626" />
                  <Text style={styles.balanceBoxLabel}>Você deve</Text>
                  <Text style={[styles.balanceBoxValue, { color: '#dc2626' }]}>
                    {formatCurrency(devoPagar.reduce((acc, t) => acc + Math.abs(Number(t.Valor ?? t.valor ?? 0)), 0))}
                  </Text>
                </View>
                <View style={[styles.balanceBox, { backgroundColor: '#ecfdf5', borderColor: '#a7f3d0' }]}>
                  <TrendingUp size={18} color="#059669" />
                  <Text style={styles.balanceBoxLabel}>Você vai receber</Text>
                  <Text style={[styles.balanceBoxValue, { color: '#059669' }]}>
                    {formatCurrency(vouReceber.reduce((acc, t) => acc + Math.abs(Number(t.Valor ?? t.valor ?? 0)), 0))}
                  </Text>
                </View>
              </View>

              <Card style={styles.section}>
                <Text style={styles.sectionLabel}>Você deve pagar</Text>
                {devoPagar.length === 0 ? (
                  <Text style={styles.empty}>Nenhum pagamento pendente</Text>
                ) : (
                  devoPagar.map((t, idx) => {
                    const credorId = String(t.CredorId ?? t.credorId);
                    const valor = Number(t.Valor ?? t.valor ?? 0);
                    const credor = getMemberById(credorId);
                    const nomeCredor = credor?.nome ?? credorId;
                    const key = `${meId}->${credorId}`;
                    const marcado = !!paidSet[key];
                    return (
                      <View key={idx} style={styles.pagamentoRow}>
                        <View style={{ flex: 1 }}>
                          <Text style={styles.name}>{nomeCredor}</Text>
                          <Text style={styles.negative}>- {formatCurrency(Math.abs(valor))}</Text>
                          {!credor?.chavePix && (
                            <Text style={styles.pixWarning}>PIX não informado</Text>
                          )}
                        </View>
                        <View style={{ alignItems: 'flex-end' }}>
                          {credor?.chavePix ? (
                            <TouchableOpacity onPress={() => pagarComPix(String(credor.chavePix), nomeCredor, Math.abs(valor))} style={styles.pixPayButton}>
                              <QrCode size={15} color="#fff" />
                              <Text style={styles.pixPayButtonText}>Pagar com Pix</Text>
                            </TouchableOpacity>
                          ) : null}
                          <TouchableOpacity
                            onPress={() => togglePaid(key)}
                            style={[styles.markButton, marcado && styles.markButtonActive]}
                          >
                            <Text style={[styles.markButtonText, marcado && styles.markButtonTextActive]}>{marcado ? 'Pago' : 'Eu paguei'}</Text>
                          </TouchableOpacity>
                        </View>
                      </View>
                    );
                  })
                )}
              </Card>

              <Card style={styles.section}>
                <Text style={styles.sectionLabel}>Você vai receber</Text>
                {vouReceber.length === 0 ? (
                  <Text style={styles.empty}>Nenhum recebimento pendente</Text>
                ) : (
                  vouReceber.map((t, idx) => {
                    const devedorId = String(t.DevedorId ?? t.devedorId);
                    const valor = Number(t.Valor ?? t.valor ?? 0);
                    const devedor = getMemberById(devedorId);
                    const nomeDevedor = devedor?.nome ?? devedorId;
                    const key = `${devedorId}->${meId}`;
                    const marcado = !!receivedSet[key];
                    return (
                      <View key={idx} style={styles.pagamentoRow}>
                        <View style={{ flex: 1 }}>
                          <Text style={styles.name}>{nomeDevedor}</Text>
                          <Text style={styles.positive}>+ {formatCurrency(Math.abs(valor))}</Text>
                          {!currentUser?.chavePix && (
                            <Text style={styles.pixWarning}>Cadastre sua chave Pix no perfil para facilitar o recebimento</Text>
                          )}
                        </View>
                        <TouchableOpacity
                          onPress={() => toggleReceived(key)}
                          style={[styles.markButton, marcado && styles.markButtonActive]}
                        >
                          <Text style={[styles.markButtonText, marcado && styles.markButtonTextActive]}>{marcado ? 'Recebido' : 'Recebi'}</Text>
                        </TouchableOpacity>
                      </View>
                    );
                  })
                )}
              </Card>
            </>
          )}
        </ScrollView>

        {/* Página 5: Resumo */}
        <ScrollView
          style={{ width: SCREEN_WIDTH }}
          contentContainerStyle={styles.pageContent}
          refreshControl={<RefreshControl refreshing={refreshing} onRefresh={onRefresh} colors={['#059669']} />}
        >
          {group.finalizado ? (
            <View style={styles.pdfSection}>
              <Button
                title={aiLoading ? 'Gerando resumo...' : 'Resumo IA do Rateio'}
                onPress={handleAiSummary}
                disabled={aiLoading}
                style={styles.pdfButton}
                icon={<Sparkles size={18} color="#ffffff" />}
              />
              <Button
                title={pdfLoading ? 'Gerando PDF...' : 'Gerar PDF do Rateio'}
                onPress={handleGeneratePdf}
                disabled={pdfLoading}
                loading={pdfLoading}
                style={styles.pdfButton}
                icon={pdfLoading ? undefined : <Download size={18} color="#ffffff" />}
              />
              <Button
                title="Ver Resumo de Rateio"
                onPress={() => navigation.navigate('Resumo', { groupId: id })}
                style={styles.pdfButton}
              />
              <Button
                title="Ver Transações Simplificadas"
                onPress={() => navigation.navigate('Finalizado', { groupId: id })}
                style={styles.pdfButton}
              />
              {aiSummary ? (
                <AiResultCard title="Resumo da IA" content={aiSummary} />
              ) : null}
            </View>
          ) : (
            <Card style={styles.emptyResumoCard}>
              <Wallet size={28} color={colors.text.muted} />
              <Text style={styles.emptyResumoText}>Resumo disponível após finalizar o grupo</Text>
              <Text style={styles.emptyResumoSub}>
                Quando finalizar, você poderá ver o rateio, gerar PDF e conferir o resumo gerado por IA.
              </Text>
            </Card>
          )}
        </ScrollView>

        {/* Página 5: Configurações */}
        <ScrollView
          style={{ width: SCREEN_WIDTH }}
          contentContainerStyle={styles.pageContent}
          refreshControl={<RefreshControl refreshing={refreshing} onRefresh={onRefresh} colors={['#059669']} />}
        >
          <Card style={styles.groupInfoCard}>
            <View style={styles.infoRow}>
              <View style={{ flexDirection: 'row', alignItems: 'center', gap: 6 }}>
                <Calendar size={14} color={colors.text.muted} />
                <Text style={styles.infoLabel}>Criado em</Text>
              </View>
              <Text style={styles.infoValue}>{new Date(group.criadoEm).toLocaleDateString('pt-BR')}</Text>
            </View>
          </Card>

          {!group.finalizado ? (
            <View style={styles.finalizeSection}>
              <Text style={styles.configSectionTitle}>Finalizar grupo</Text>
              <Text style={styles.finalizeHint}>
                Após finalizar, não será mais possível adicionar despesas ou membros. O rateio final será calculado.
              </Text>
              <Button
                title="Finalizar Grupo"
                onPress={handleFinalizeGroup}
                style={styles.finalizeButton}
                icon={<Lock size={18} color="#ffffff" />}
                disabled={expenses.length === 0}
              />
              {expenses.length === 0 && (
                <Text style={styles.finalizeHint}>
                  Adicione pelo menos uma despesa antes de finalizar.
                </Text>
              )}
            </View>
          ) : (
            <Card style={styles.emptyResumoCard}>
              <Lock size={24} color={colors.text.muted} />
              <Text style={styles.emptyResumoText}>Grupo finalizado</Text>
              <Text style={styles.emptyResumoSub}>Este grupo já foi encerrado e não pode mais ser alterado.</Text>
            </Card>
          )}
        </ScrollView>
      </ScrollView>

      {/* Modal Editar Descrição */}
      <Modal visible={showEditDescDialog} transparent animationType="fade" onRequestClose={() => setShowEditDescDialog(false)}>
        <View style={styles.modalOverlay}>
          <View style={styles.modalCard}>
            <Text style={styles.modalTitle}>Editar descrição</Text>
            <Text style={[styles.modalText, { marginBottom: 12 }]}>
              Capriche nos detalhes (objetivo, prazo, quantidade de pessoas, local). Isso ajuda a IA a trazer sugestões mais reais para o grupo.
            </Text>
            <TextInput
              style={styles.descEditInput}
              value={editDescValue}
              onChangeText={setEditDescValue}
              placeholder="Ex.: Viagem de 5 dias para a praia em janeiro, 4 pessoas, queremos saber quanto economizar por mês e quanto de comida comprar."
              placeholderTextColor="#9ca3af"
              multiline
              numberOfLines={5}
              textAlignVertical="top"
            />
            <View style={styles.modalActions}>
              <Button title="Cancelar" variant="outline" onPress={() => setShowEditDescDialog(false)} />
              <Button
                title={savingDesc ? 'Salvando...' : 'Salvar'}
                onPress={handleSaveDescricao}
                loading={savingDesc}
              />
            </View>
          </View>
        </View>
      </Modal>

      {/* Modal Finalizar */}
      <Modal visible={showFinalizeDialog} transparent animationType="fade" onRequestClose={() => setShowFinalizeDialog(false)}>
        <View style={styles.modalOverlay}>
          <View style={styles.modalCard}>
            <View style={{ flexDirection: 'row', alignItems: 'center', marginBottom: 12 }}>
              <Lock size={20} color="#059669" />
              <Text style={styles.modalTitle}>Finalizar Grupo</Text>
            </View>
            <Text style={styles.modalText}>
              Tem certeza? Após finalizar não será mais possível adicionar despesas ou membros.
            </Text>
            <View style={styles.modalActions}>
              <Button title="Cancelar" variant="outline" onPress={() => setShowFinalizeDialog(false)} />
              <Button
                title={finalizeLoading ? 'Finalizando...' : 'Sim, Finalizar'}
                onPress={async () => {
                  try {
                    setFinalizeLoading(true);
                    await api.put(`/groups/${id}/finalize`);
                    setShowFinalizeDialog(false);
                    showToast('Grupo finalizado com sucesso!', 'success');
                    await loadGroupData();
                  } catch (error: any) {
                    showToast(error?.response?.data?.message || 'Erro ao finalizar grupo', 'error');
                  } finally {
                    setFinalizeLoading(false);
                  }
                }}
              />
            </View>
          </View>
        </View>
      </Modal>

      {/* Modal Excluir Despesa */}
      <Modal visible={showDeleteDialog} transparent animationType="fade" onRequestClose={() => setShowDeleteDialog(false)}>
        <View style={styles.modalOverlay}>
          <View style={styles.modalCard}>
            <Text style={styles.modalTitle}>Remover despesa</Text>
            <Text style={styles.modalText}>Deseja remover esta despesa? Esta ação não pode ser desfeita.</Text>
            <View style={styles.modalActions}>
              <Button title="Cancelar" variant="outline" onPress={() => setShowDeleteDialog(false)} />
              <Button
                title={deletingExpense ? 'Removendo...' : 'Remover'}
                onPress={async () => {
                  if (!expenseToDelete) { setShowDeleteDialog(false); return; }
                  try {
                    setDeletingExpense(true);
                    await api.delete(`/expenses/${expenseToDelete.id}`);
                    setExpenses(prev => prev.filter(e => e.id !== expenseToDelete.id));
                    showToast('Despesa removida', 'success');
                    setShowDeleteDialog(false);
                    setExpenseToDelete(null);
                  } catch {
                    showToast('Erro ao remover despesa', 'error');
                  } finally {
                    setDeletingExpense(false);
                  }
                }}
              />
            </View>
          </View>
        </View>
      </Modal>
    </SafeAreaView>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1, backgroundColor: '#f0fdf4' },
  loadingContainer: { flex: 1, justifyContent: 'center', alignItems: 'center', backgroundColor: '#f0fdf4' },
  header: {
    paddingHorizontal: 16,
    paddingTop: 12,
    paddingBottom: 0,
    shadowColor: '#000',
    shadowOffset: { width: 0, height: 2 },
    shadowOpacity: 0.1,
    shadowRadius: 8,
    elevation: 4,
  },
  headerContent: { maxWidth: 896, alignSelf: 'center', width: '100%' },
  headerTopRow: { flexDirection: 'row', alignItems: 'center', marginBottom: 14 },
  backButton: {
    width: 36, height: 36, borderRadius: 18,
    backgroundColor: 'rgba(255,255,255,0.2)',
    alignItems: 'center', justifyContent: 'center',
  },
  headerTitleBlock: { flex: 1, marginHorizontal: 10 },
  headerTitle: { fontSize: 18, fontWeight: 'bold', color: '#fff' },
  headerSubtitle: { fontSize: 12, color: '#d1fae5', marginTop: 2 },
  tabBar: {
    flexDirection: 'row',
    marginHorizontal: -16,
    paddingHorizontal: 8,
  },
  tabItem: {
    flex: 1,
    alignItems: 'center',
    justifyContent: 'center',
    paddingVertical: 10,
    gap: 3,
    borderTopLeftRadius: 12,
    borderTopRightRadius: 12,
  },
  tabItemActive: {
    backgroundColor: '#f0fdf4',
  },
  tabLabel: { fontSize: 10, fontWeight: '600', color: 'rgba(255,255,255,0.85)' },
  tabLabelActive: { color: '#059669' },
  pageContent: { padding: 16, paddingBottom: 32 },
  groupInfoCard: { marginBottom: 16 },
  infoRow: { flexDirection: 'row', justifyContent: 'space-between', alignItems: 'flex-start', marginBottom: 10, gap: 12 },
  infoLabel: { fontSize: 13, color: '#6b7280', fontWeight: '500', flexShrink: 0 },
  infoValue: { fontSize: 13, color: '#374151', fontWeight: '600', flex: 1, textAlign: 'right' },
  descEditRow: { flexDirection: 'row', alignItems: 'flex-start', marginBottom: 12, paddingBottom: 12, borderBottomWidth: 1, borderBottomColor: '#f3f4f6' },
  descEmptyHint: { fontSize: 12, color: '#9ca3af', fontStyle: 'italic', marginTop: 4, lineHeight: 17 },
  descEditInput: {
    borderWidth: 1, borderColor: '#e5e7eb', borderRadius: 12, padding: 12,
    fontSize: 14, color: '#111827', minHeight: 110, backgroundColor: '#f9fafb',
  },
  // Pagamentos
  balanceSummaryRow: { flexDirection: 'row', gap: 12, marginBottom: 16 },
  balanceBox: { flex: 1, borderWidth: 1.5, borderRadius: 14, padding: 14, alignItems: 'flex-start', gap: 6 },
  balanceBoxLabel: { fontSize: 12, fontWeight: '600', color: colors.text.secondary },
  balanceBoxValue: { fontSize: 18, fontWeight: '800' },
  section: { marginBottom: 16 },
  sectionLabel: { fontSize: 16, fontWeight: '600', color: colors.text.secondary, marginBottom: 8 },
  pagamentoRow: { flexDirection: 'row', justifyContent: 'space-between', paddingVertical: 8, borderTopWidth: 1, borderTopColor: '#f3f4f6' },
  name: { fontSize: 14, color: colors.text.primary, fontWeight: '600' },
  negative: { fontSize: 14, color: '#dc2626', fontWeight: '600', marginTop: 2 },
  positive: { fontSize: 14, color: colors.secondary.main, fontWeight: '600', marginTop: 2 },
  empty: { fontSize: 14, color: colors.text.muted },
  pixWarning: { color: '#d97706', marginTop: 4, fontSize: 12 },
  pixPayButton: { flexDirection: 'row', alignItems: 'center', gap: 6, backgroundColor: '#059669', paddingVertical: 8, paddingHorizontal: 12, borderRadius: 10, shadowColor: '#059669', shadowOpacity: 0.3, shadowRadius: 4, shadowOffset: { width: 0, height: 2 }, elevation: 2 },
  pixPayButtonText: { color: '#fff', fontWeight: '700', fontSize: 13 },
  markButton: { paddingVertical: 6, paddingHorizontal: 12, backgroundColor: colors.background.primary, borderWidth: 1, borderColor: colors.border, borderRadius: 8, marginTop: 8 },
  markButtonActive: { backgroundColor: colors.success.light, borderColor: colors.success.main },
  markButtonText: { color: colors.text.primary, fontSize: 13 },
  markButtonTextActive: { color: colors.success.dark },
  // Plan card
  planCard: { marginBottom: 16, borderWidth: 1, borderColor: '#ede9fe' },
  planHeader: { flexDirection: 'row', alignItems: 'center', gap: 8, marginBottom: 6 },
  planTitle: { fontSize: 16, fontWeight: '700', color: '#7c3aed' },
  planSubtitle: { fontSize: 13, color: '#6b7280', marginBottom: 12 },
  planInput: {
    borderWidth: 1,
    borderColor: '#e5e7eb',
    borderRadius: 10,
    padding: 12,
    fontSize: 14,
    color: '#374151',
    backgroundColor: '#fafafa',
  },
  planResult: {
    marginTop: 14,
    backgroundColor: '#f5f3ff',
    borderRadius: 10,
    padding: 14,
    borderLeftWidth: 3,
    borderLeftColor: '#8b5cf6',
  },
  planResultTitle: { fontSize: 13, fontWeight: '700', color: '#7c3aed', marginBottom: 8 },
  planResultText: { fontSize: 13, color: '#374151', lineHeight: 20 },
  // Section
  sectionHeader: { flexDirection: 'row', alignItems: 'center', gap: 8, marginBottom: 12 },
  sectionTitle: { fontSize: 18, fontWeight: '600', color: '#374151' },
  configSectionTitle: { fontSize: 16, fontWeight: '700', color: '#374151', marginBottom: 6 },
  // Member
  memberCard: { marginBottom: 10 },
  memberInfo: { flexDirection: 'row', alignItems: 'center' },
  memberAvatar: {
    width: 44, height: 44, borderRadius: 22,
    backgroundColor: '#059669',
    justifyContent: 'center', alignItems: 'center', marginRight: 12,
  },
  memberAvatarText: { color: '#fff', fontSize: 18, fontWeight: '700' },
  memberDetails: { flex: 1 },
  memberName: { fontSize: 15, fontWeight: '600', color: '#374151' },
  memberEmail: { fontSize: 13, color: '#6b7280' },
  memberPix: { fontSize: 12, color: '#059669', marginTop: 2 },
  // Expense
  expenseCard: { marginBottom: 10 },
  expenseHeader: { flexDirection: 'row', justifyContent: 'space-between', alignItems: 'center', gap: 8 },
  expenseDescription: { fontSize: 15, fontWeight: '600', color: '#374151', flex: 1 },
  expenseAmount: { fontSize: 15, fontWeight: '700', color: '#059669', flexShrink: 0 },
  expenseDetails: { marginTop: 6 },
  expenseDetail: { fontSize: 13, color: '#6b7280' },
  // Swipe actions
  swipeActions: { flexDirection: 'row', gap: 6, alignItems: 'center', paddingHorizontal: 6 },
  swipeOpenButton: { backgroundColor: '#10b981', paddingVertical: 8, paddingHorizontal: 12, borderRadius: 10, flexDirection: 'row', alignItems: 'center', gap: 4 },
  swipeDeleteButton: { backgroundColor: '#ef4444', paddingVertical: 8, paddingHorizontal: 12, borderRadius: 10, flexDirection: 'row', alignItems: 'center', gap: 4 },
  swipeButtonText: { color: '#fff', fontWeight: '700', fontSize: 13 },
  // Buttons
  addButton: { marginTop: 10 },
  finalizeSection: { marginTop: 4, marginBottom: 24 },
  finalizeButton: { marginTop: 12, marginBottom: 8 },
  finalizeHint: { fontSize: 13, color: '#6b7280', marginBottom: 4 },
  pdfSection: { marginTop: 4, marginBottom: 32, gap: 8 },
  pdfButton: {},
  emptyResumoCard: { alignItems: 'center', paddingVertical: 36, gap: 8 },
  emptyResumoText: { fontSize: 15, fontWeight: '700', color: colors.text.secondary, marginTop: 4 },
  emptyResumoSub: { fontSize: 13, color: colors.text.tertiary, textAlign: 'center', paddingHorizontal: 8 },
  // AI card
  aiCard: { marginTop: 4, borderWidth: 1, borderColor: '#ede9fe' },
  aiCardTitle: { fontSize: 15, fontWeight: '700', color: '#7c3aed', marginLeft: 8 },
  aiCardText: { fontSize: 14, color: '#374151', lineHeight: 21 },
  // Modal
  modalOverlay: {
    position: 'absolute', top: 0, left: 0, right: 0, bottom: 0,
    backgroundColor: 'rgba(0,0,0,0.35)',
    justifyContent: 'center', alignItems: 'center', padding: 24,
  },
  modalCard: {
    width: '100%', maxWidth: 480,
    backgroundColor: '#fff', borderRadius: 16, padding: 20,
    shadowColor: '#000', shadowOffset: { width: 0, height: 4 },
    shadowOpacity: 0.2, shadowRadius: 10, elevation: 8,
  },
  modalTitle: { marginLeft: 8, fontSize: 18, fontWeight: '700', color: '#111827' },
  modalText: { color: '#6b7280', marginBottom: 20, fontSize: 14, lineHeight: 20 },
  modalActions: { flexDirection: 'row', justifyContent: 'flex-end', gap: 12 },
});
