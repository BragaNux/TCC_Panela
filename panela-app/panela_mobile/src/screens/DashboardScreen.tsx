import React, { useEffect, useMemo, useRef, useState } from 'react';
import { View, Text, StyleSheet, ScrollView, TouchableOpacity, Alert, Animated } from 'react-native';
import { SafeAreaView } from 'react-native-safe-area-context';
import { LinearGradient } from 'expo-linear-gradient';
import { Card } from '../components/Card';
import { MemberAvatar } from '../components/MemberAvatar';
import { StatusBadge } from '../components/StatusBadge';
import { useAuthStore } from '../store/auth';
import { useGroupsStore } from '../store/groups';
import { colors } from '../constants/colors';
import { formatCurrency } from '../utils/formatters';
import {
  Bell, LogOut, PlusCircle, Users, Wallet,
  ChevronRight, Sparkles, FolderClock,
} from 'lucide-react-native';
import { RateioIcon } from '../components/icons/RateioIcon';
import { useNotificationsStore } from '../store/notifications';
import { useFocusEffect } from '@react-navigation/native';

function getGreeting() {
  const hour = new Date().getHours();
  if (hour < 12) return 'Bom dia';
  if (hour < 18) return 'Boa tarde';
  return 'Boa noite';
}

function QuickActionCard({ qa }: { qa: { label: string; icon: any; color: string; onPress: () => void; badge?: number } }) {
  const scale = useRef(new Animated.Value(1)).current;

  const onPressIn = () => Animated.spring(scale, { toValue: 0.95, useNativeDriver: true, friction: 7, tension: 120 }).start();
  const onPressOut = () => Animated.spring(scale, { toValue: 1, useNativeDriver: true, friction: 5, tension: 80 }).start();

  return (
    <Animated.View style={[styles.quickActionCard, { transform: [{ scale }] }]}>
      <TouchableOpacity
        style={[styles.quickActionCardInner, { backgroundColor: qa.color + '12', borderColor: qa.color + '30' }]}
        onPress={qa.onPress}
        onPressIn={onPressIn}
        onPressOut={onPressOut}
        activeOpacity={0.9}
      >
        <View style={[styles.quickActionChip, { backgroundColor: qa.color }]}>
          <qa.icon size={18} color="#fff" strokeWidth={2.2} />
          {!!qa.badge && qa.badge > 0 && (
            <View style={styles.quickActionBadge}>
              <Text style={styles.quickActionBadgeText}>{qa.badge > 9 ? '9+' : qa.badge}</Text>
            </View>
          )}
        </View>
        <Text style={[styles.quickActionCardLabel, { color: qa.color }]} numberOfLines={1}>{qa.label}</Text>
        <ChevronRight size={14} color={qa.color} style={styles.quickActionChevron} />
      </TouchableOpacity>
    </Animated.View>
  );
}

export default function DashboardScreen({ navigation }: any) {
  const { user, logout } = useAuthStore();
  const { groups, fetchGroups } = useGroupsStore();
  const { unreadCount, fetchUnreadCount } = useNotificationsStore();
  const [tab, setTab] = useState<'ativos' | 'finalizados'>('ativos');

  useEffect(() => {
    loadData();
    fetchUnreadCount();
  }, []);

  useFocusEffect(
    React.useCallback(() => {
      let stopped = false;
      const refresh = async () => {
        if (!stopped) await fetchGroups();
      };
      refresh();
      const interval = setInterval(refresh, 5000);
      return () => {
        stopped = true;
        clearInterval(interval);
      };
    }, [fetchGroups])
  );

  const loadData = async () => {
    try {
      await fetchGroups();
    } catch (error) {
      Alert.alert('Erro', 'Erro ao carregar grupos');
    }
  };

  const handleLogout = () => {
    Alert.alert('Sair da conta', 'Tem certeza que deseja sair?', [
      { text: 'Cancelar', style: 'cancel' },
      { text: 'Sair', style: 'destructive', onPress: async () => {
        try { await logout(); } catch { Alert.alert('Erro', 'Erro ao fazer logout'); }
      } },
    ]);
  };

  const ativos = useMemo(() => groups.filter(g => !g.finalizado), [groups]);
  const finalizados = useMemo(() => groups.filter(g => g.finalizado), [groups]);
  const totalBalance = groups.reduce((sum, group) => sum + (group.totalExpense || 0), 0);
  const totalAtivo = ativos.reduce((sum, group) => sum + (group.totalExpense || 0), 0);
  const listaVisivel = tab === 'ativos' ? ativos : finalizados;

  const quickActions = [
    { label: 'Criar Grupo', icon: PlusCircle, color: '#059669', onPress: () => navigation.navigate('CriarGrupo') },
    { label: 'Rateio & IA', icon: RateioIcon, color: '#7c3aed', onPress: () => navigation.navigate('Rateio') },
    { label: 'Amigos', icon: Users, color: '#2563eb', onPress: () => navigation.navigate('Amigos') },
    { label: 'Notificações', icon: Bell, color: '#d97706', onPress: () => navigation.navigate('Notificacoes'), badge: unreadCount },
  ];

  return (
    <SafeAreaView style={styles.container} edges={['top']}>
      <LinearGradient colors={['#047857', '#059669', '#10b981']} start={{ x: 0, y: 0 }} end={{ x: 1, y: 1 }} style={styles.header}>
        <View style={styles.headerContent}>
          <View style={styles.headerTop}>
            <TouchableOpacity style={styles.avatarTouch} onPress={() => navigation.navigate('Perfil')}>
              <MemberAvatar name={user?.nome || ''} size="medium" />
            </TouchableOpacity>
            <View style={{ flex: 1, marginLeft: 12 }}>
              <Text style={styles.greeting}>{getGreeting()},</Text>
              <Text style={styles.userName} numberOfLines={1}>{user?.nome ?? 'Usuário'}</Text>
            </View>
            <TouchableOpacity onPress={() => navigation.navigate('Notificacoes')} style={styles.iconButton}>
              <Bell size={20} color="#fff" />
              {unreadCount > 0 && (
                <View style={styles.notificationBadge}>
                  <Text style={styles.notificationBadgeText}>{unreadCount > 9 ? '9+' : unreadCount}</Text>
                </View>
              )}
            </TouchableOpacity>
            <TouchableOpacity onPress={handleLogout} style={styles.iconButton}>
              <LogOut size={19} color="#fff" />
            </TouchableOpacity>
          </View>

          <View style={styles.heroCard}>
            <View style={{ flex: 1 }}>
              <Text style={styles.heroLabel}>Total movimentado</Text>
              <Text style={styles.heroValue}>{formatCurrency(totalBalance)}</Text>
              <Text style={styles.heroSub}>{formatCurrency(totalAtivo)} em grupos ativos</Text>
            </View>
            <View style={styles.heroDivider} />
            <View style={styles.heroStats}>
              <View style={styles.heroStatItem}>
                <Text style={styles.heroStatValue}>{ativos.length}</Text>
                <Text style={styles.heroStatLabel}>ativos</Text>
              </View>
              <View style={styles.heroStatItem}>
                <Text style={styles.heroStatValue}>{finalizados.length}</Text>
                <Text style={styles.heroStatLabel}>concluídos</Text>
              </View>
            </View>
          </View>
        </View>
      </LinearGradient>

      <ScrollView style={styles.content} contentContainerStyle={{ paddingBottom: 24 }} showsVerticalScrollIndicator={false}>
        <View style={styles.quickActionsGrid}>
          {quickActions.map((qa) => (
            <QuickActionCard key={qa.label} qa={qa} />
          ))}
        </View>

        <View style={styles.sectionHeaderRow}>
          <Text style={styles.sectionTitle}>Meus Grupos</Text>
          <View style={styles.segmented}>
            <TouchableOpacity
              style={[styles.segment, tab === 'ativos' && styles.segmentActive]}
              onPress={() => setTab('ativos')}
            >
              <Text style={[styles.segmentText, tab === 'ativos' && styles.segmentTextActive]}>Ativos</Text>
            </TouchableOpacity>
            <TouchableOpacity
              style={[styles.segment, tab === 'finalizados' && styles.segmentActive]}
              onPress={() => setTab('finalizados')}
            >
              <Text style={[styles.segmentText, tab === 'finalizados' && styles.segmentTextActive]}>Finalizados</Text>
            </TouchableOpacity>
          </View>
        </View>

        {listaVisivel.length === 0 ? (
          <Card style={styles.emptyCard}>
            {tab === 'ativos' ? (
              <>
                <Sparkles size={28} color={colors.primary.main} />
                <Text style={styles.emptyText}>Nenhum grupo ativo</Text>
                <Text style={styles.emptySubtext}>Crie um grupo para começar a dividir despesas com seus amigos.</Text>
                <TouchableOpacity style={styles.emptyCta} onPress={() => navigation.navigate('CriarGrupo')}>
                  <PlusCircle size={16} color="#fff" />
                  <Text style={styles.emptyCtaText}>Criar Novo Grupo</Text>
                </TouchableOpacity>
              </>
            ) : (
              <>
                <FolderClock size={28} color={colors.text.muted} />
                <Text style={styles.emptyText}>Nenhum grupo finalizado</Text>
                <Text style={styles.emptySubtext}>O histórico de grupos finalizados aparecerá aqui.</Text>
              </>
            )}
          </Card>
        ) : (
          listaVisivel.map((group) => (
            <TouchableOpacity
              key={group.id}
              style={styles.groupItem}
              onPress={() => navigation.navigate('Grupo', { id: group.id })}
              activeOpacity={0.8}
            >
              <Card style={{ padding: 0, overflow: 'hidden' }}>
                <View style={[styles.groupAccent, { backgroundColor: group.finalizado ? '#d1d5db' : colors.primary.main }]} />
                <View style={styles.groupBody}>
                  <View style={styles.groupHeader}>
                    <View style={styles.groupTitleContainer}>
                      <View style={styles.groupIconBubble}>
                        <Wallet size={16} color={group.finalizado ? colors.text.muted : colors.primary.main} />
                      </View>
                      <View style={{ flex: 1, marginLeft: 10 }}>
                        <Text style={styles.groupName} numberOfLines={1} ellipsizeMode="tail">{group.nome}</Text>
                        <Text style={styles.groupMembers}>{group.memberCount ?? 0} membros</Text>
                      </View>
                    </View>
                    <ChevronRight size={18} color={colors.text.muted} />
                  </View>

                  {group.descricao ? (
                    <Text style={styles.groupDescription} numberOfLines={2} ellipsizeMode="tail">{group.descricao}</Text>
                  ) : null}

                  <View style={styles.groupFooter}>
                    <StatusBadge status={group.finalizado ? 'finalized' : 'active'} size="small" />
                    <Text style={styles.groupAmount}>{formatCurrency(group.totalExpense || 0)}</Text>
                  </View>
                  {group.finalizadoEm && (
                    <Text style={styles.groupFinalizedDate}>
                      Finalizado em {new Date(group.finalizadoEm).toLocaleDateString('pt-BR')}
                    </Text>
                  )}
                </View>
              </Card>
            </TouchableOpacity>
          ))
        )}
      </ScrollView>
    </SafeAreaView>
  );
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
    backgroundColor: colors.background.secondary,
  },
  header: {
    paddingHorizontal: 16,
    paddingTop: 12,
    paddingBottom: 22,
    borderBottomLeftRadius: 28,
    borderBottomRightRadius: 28,
  },
  headerContent: {
    maxWidth: 896,
    alignSelf: 'center',
    width: '100%',
  },
  headerTop: {
    flexDirection: 'row',
    alignItems: 'center',
    marginBottom: 18,
  },
  avatarTouch: {
    borderWidth: 2,
    borderColor: 'rgba(255,255,255,0.5)',
    borderRadius: 24,
  },
  greeting: {
    color: 'rgba(255,255,255,0.85)',
    fontSize: 13,
  },
  userName: {
    color: '#fff',
    fontSize: 18,
    fontWeight: '700',
  },
  iconButton: {
    width: 38,
    height: 38,
    borderRadius: 19,
    backgroundColor: 'rgba(255,255,255,0.16)',
    alignItems: 'center',
    justifyContent: 'center',
    marginLeft: 8,
  },
  notificationBadge: {
    position: 'absolute',
    top: -2,
    right: -2,
    backgroundColor: '#ef4444',
    borderRadius: 9,
    minWidth: 16,
    height: 16,
    paddingHorizontal: 3,
    alignItems: 'center',
    justifyContent: 'center',
    borderWidth: 1.5,
    borderColor: '#047857',
  },
  notificationBadgeText: {
    color: '#fff',
    fontSize: 9,
    fontWeight: '700',
  },
  heroCard: {
    flexDirection: 'row',
    backgroundColor: 'rgba(255,255,255,0.14)',
    borderRadius: 20,
    padding: 18,
    alignItems: 'center',
  },
  heroLabel: {
    color: 'rgba(255,255,255,0.8)',
    fontSize: 12,
    fontWeight: '600',
    marginBottom: 4,
  },
  heroValue: {
    color: '#fff',
    fontSize: 26,
    fontWeight: '800',
  },
  heroSub: {
    color: 'rgba(255,255,255,0.75)',
    fontSize: 11,
    marginTop: 4,
  },
  heroDivider: {
    width: 1,
    height: 44,
    backgroundColor: 'rgba(255,255,255,0.25)',
    marginHorizontal: 14,
  },
  heroStats: {
    flexDirection: 'row',
    gap: 16,
  },
  heroStatItem: {
    alignItems: 'center',
  },
  heroStatValue: {
    color: '#fff',
    fontSize: 18,
    fontWeight: '800',
  },
  heroStatLabel: {
    color: 'rgba(255,255,255,0.75)',
    fontSize: 10,
    marginTop: 2,
  },
  content: {
    flex: 1,
    padding: 16,
  },
  quickActionsGrid: {
    flexDirection: 'row',
    flexWrap: 'wrap',
    justifyContent: 'space-between',
    marginBottom: 24,
    gap: 12,
  },
  quickActionCard: {
    width: '47%',
  },
  quickActionCardInner: {
    borderRadius: 18,
    borderWidth: 1.5,
    padding: 14,
  },
  quickActionChip: {
    width: 36,
    height: 36,
    borderRadius: 12,
    alignItems: 'center',
    justifyContent: 'center',
    marginBottom: 10,
  },
  quickActionCardLabel: {
    fontSize: 14,
    fontWeight: '700',
  },
  quickActionChevron: {
    position: 'absolute',
    top: 14,
    right: 12,
  },
  quickActionBadge: {
    position: 'absolute',
    top: -4,
    right: -4,
    backgroundColor: '#ef4444',
    borderRadius: 8,
    minWidth: 16,
    height: 16,
    paddingHorizontal: 3,
    alignItems: 'center',
    justifyContent: 'center',
    borderWidth: 1.5,
    borderColor: '#fff',
  },
  quickActionBadgeText: {
    color: '#fff',
    fontSize: 9,
    fontWeight: '700',
  },
  sectionHeaderRow: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
    marginBottom: 14,
  },
  sectionTitle: {
    fontSize: 19,
    fontWeight: '700',
    color: colors.text.primary,
  },
  segmented: {
    flexDirection: 'row',
    backgroundColor: '#e5e7eb',
    borderRadius: 10,
    padding: 3,
  },
  segment: {
    paddingVertical: 6,
    paddingHorizontal: 12,
    borderRadius: 8,
  },
  segmentActive: {
    backgroundColor: '#fff',
    shadowColor: '#000',
    shadowOpacity: 0.08,
    shadowRadius: 3,
    elevation: 1,
  },
  segmentText: {
    fontSize: 12,
    fontWeight: '600',
    color: colors.text.muted,
  },
  segmentTextActive: {
    color: colors.primary.main,
  },
  emptyCard: {
    alignItems: 'center',
    paddingVertical: 36,
    gap: 8,
  },
  emptyText: {
    fontSize: 16,
    fontWeight: '600',
    color: colors.text.secondary,
    marginTop: 4,
  },
  emptySubtext: {
    fontSize: 13,
    color: colors.text.tertiary,
    textAlign: 'center',
    paddingHorizontal: 12,
  },
  emptyCta: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 6,
    backgroundColor: colors.primary.main,
    paddingVertical: 10,
    paddingHorizontal: 18,
    borderRadius: 12,
    marginTop: 10,
  },
  emptyCtaText: {
    color: '#fff',
    fontWeight: '700',
    fontSize: 13,
  },
  groupItem: {
    marginBottom: 14,
  },
  groupAccent: {
    height: 4,
  },
  groupBody: {
    padding: 16,
  },
  groupHeader: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
    marginBottom: 8,
  },
  groupTitleContainer: {
    flexDirection: 'row',
    alignItems: 'center',
    flex: 1,
  },
  groupIconBubble: {
    width: 34,
    height: 34,
    borderRadius: 12,
    backgroundColor: colors.background.secondary,
    alignItems: 'center',
    justifyContent: 'center',
  },
  groupName: {
    fontSize: 16,
    fontWeight: '700',
    color: colors.text.primary,
  },
  groupAmount: {
    fontSize: 16,
    fontWeight: '700',
    color: colors.secondary.main,
  },
  groupDescription: {
    fontSize: 13,
    color: colors.text.secondary,
    marginBottom: 10,
  },
  groupFooter: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
  },
  groupMembers: {
    fontSize: 12,
    color: colors.text.tertiary,
    marginTop: 1,
  },
  groupFinalizedDate: {
    fontSize: 11,
    color: colors.text.muted,
    marginTop: 6,
  },
});
