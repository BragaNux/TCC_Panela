import React, { useEffect, useState } from 'react';
import { View, Text, StyleSheet, ScrollView, TouchableOpacity, Alert } from 'react-native';
import { SafeAreaView } from 'react-native-safe-area-context';
import { LinearGradient } from 'expo-linear-gradient';
import { colors } from '../constants/colors';
import { useNotificationsStore } from '../store/notifications';
import { Bell, Check, CheckCheck, Users, Info, Trophy, ArrowLeft } from 'lucide-react-native';
import { useFocusEffect } from '@react-navigation/native';
import { api } from '../services/api';

const TYPE_LABELS: Record<string, { label: string; color: string }> = {
  group_invite: { label: 'Convite de Grupo', color: '#8b5cf6' },
  group_finalized: { label: 'Grupo Finalizado', color: '#059669' },
  member_joined: { label: 'Novo Membro', color: '#3b82f6' },
  friend_request: { label: 'Pedido de Amizade', color: '#f59e0b' },
  general: { label: 'Geral', color: '#6b7280' },
};

function NotificationIcon({ type }: { type: string }) {
  const size = 18;
  if (type === 'group_invite') return <Users size={size} color="#8b5cf6" />;
  if (type === 'group_finalized') return <Trophy size={size} color="#059669" />;
  if (type === 'member_joined') return <Users size={size} color="#3b82f6" />;
  return <Info size={size} color="#6b7280" />;
}

export default function NotificationsScreen({ navigation }: any) {
  const { items, loading, fetchNotifications, markRead, fetchUnreadCount } = useNotificationsStore();
  const [actionLoading, setActionLoading] = useState<string | null>(null);

  useEffect(() => { fetchNotifications(); }, []);
  useFocusEffect(
    React.useCallback(() => {
      fetchNotifications();
      fetchUnreadCount();
      return () => {};
    }, [])
  );

  const handleMarkAll = async () => {
    await markRead();
    await fetchUnreadCount();
  };

  const handleAcceptInvite = async (groupId: string, notifId: string) => {
    setActionLoading(notifId);
    try {
      await api.post(`/groups/${groupId}/invite/accept`);
      await markRead([notifId]);
      await fetchNotifications();
      await fetchUnreadCount();
      Alert.alert('Convite aceito!', 'Você agora faz parte do grupo.', [
        { text: 'Ver grupo', onPress: () => navigation.navigate('Grupo', { id: groupId }) },
        { text: 'OK' },
      ]);
    } catch (err: any) {
      Alert.alert('Erro', err?.response?.data?.message || 'Não foi possível aceitar o convite.');
    } finally {
      setActionLoading(null);
    }
  };

  const handleDeclineInvite = async (groupId: string, notifId: string) => {
    setActionLoading(notifId + '_decline');
    try {
      await api.post(`/groups/${groupId}/invite/decline`);
      await markRead([notifId]);
      await fetchNotifications();
      await fetchUnreadCount();
    } catch (err: any) {
      Alert.alert('Erro', err?.response?.data?.message || 'Não foi possível recusar o convite.');
    } finally {
      setActionLoading(null);
    }
  };

  return (
    <SafeAreaView style={styles.container}>
      <LinearGradient colors={['#059669', '#10b981']} start={{ x: 0, y: 0 }} end={{ x: 1, y: 1 }} style={styles.header}>
        <View style={styles.headerContent}>
          <View style={{ flexDirection: 'row', justifyContent: 'space-between', alignItems: 'center' }}>
            <View style={{ flexDirection: 'row', alignItems: 'center', gap: 10 }}>
              <TouchableOpacity onPress={() => navigation.goBack()} style={styles.backButton} hitSlop={{ top: 10, bottom: 10, left: 10, right: 10 }}>
                <ArrowLeft size={22} color="#fff" />
              </TouchableOpacity>
              <Bell size={22} color="#fff" />
              <Text style={styles.headerTitle}>Notificações</Text>
            </View>
            <TouchableOpacity onPress={handleMarkAll} style={styles.markButton}>
              <CheckCheck size={18} color={colors.text.inverse} />
              <Text style={styles.markButtonText}>Marcar lidas</Text>
            </TouchableOpacity>
          </View>
        </View>
      </LinearGradient>

      <ScrollView style={styles.content} contentContainerStyle={{ paddingBottom: 32 }}>
        {items.length === 0 && (
          <View style={styles.emptyContainer}>
            <Bell size={40} color={colors.text.muted} />
            <Text style={styles.emptyText}>Sem notificações</Text>
            <Text style={styles.emptySubtext}>Quando acontecer algo importante, você verá aqui.</Text>
          </View>
        )}

        {items.map((n) => {
          const meta = TYPE_LABELS[n.type] ?? TYPE_LABELS.general;
          const isGroupInvite = n.type === 'group_invite' && !!n.groupId && !n.isRead;
          const isAccepting = actionLoading === n.id;
          const isDeclining = actionLoading === n.id + '_decline';

          return (
            <View key={n.id} style={[styles.item, !n.isRead && styles.itemUnread]}>
              <View style={styles.itemHeader}>
                <View style={{ flexDirection: 'row', alignItems: 'center', gap: 6 }}>
                  <NotificationIcon type={n.type} />
                  <Text style={[styles.itemType, { color: meta.color }]}>{meta.label}</Text>
                </View>
                <Text style={styles.itemDate}>{new Date(n.createdAt).toLocaleString('pt-BR')}</Text>
              </View>

              <Text style={styles.itemMessage}>{n.message}</Text>

              {isGroupInvite && (
                <View style={styles.inviteActions}>
                  <TouchableOpacity
                    style={[styles.acceptBtn, (isAccepting || isDeclining) && styles.btnDisabled]}
                    onPress={() => handleAcceptInvite(n.groupId!, n.id)}
                    disabled={isAccepting || isDeclining}
                  >
                    <Check size={14} color="#fff" />
                    <Text style={styles.acceptBtnText}>{isAccepting ? 'Aceitando...' : 'Aceitar'}</Text>
                  </TouchableOpacity>
                  <TouchableOpacity
                    style={[styles.declineBtn, (isAccepting || isDeclining) && styles.btnDisabled]}
                    onPress={() => handleDeclineInvite(n.groupId!, n.id)}
                    disabled={isAccepting || isDeclining}
                  >
                    <Text style={styles.declineBtnText}>{isDeclining ? 'Recusando...' : 'Recusar'}</Text>
                  </TouchableOpacity>
                </View>
              )}

              {!n.isRead && !isGroupInvite && (
                <TouchableOpacity
                  style={styles.itemMark}
                  onPress={async () => { await markRead([n.id]); await fetchUnreadCount(); }}
                >
                  <Text style={styles.itemMarkText}>Marcar como lida</Text>
                </TouchableOpacity>
              )}
            </View>
          );
        })}
      </ScrollView>
    </SafeAreaView>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1, backgroundColor: colors.background.secondary },
  header: { paddingHorizontal: 16, paddingVertical: 20, elevation: 4 },
  headerContent: { maxWidth: 896, alignSelf: 'center', width: '100%' },
  headerTitle: { color: colors.text.inverse, fontSize: 22, fontWeight: '700' },
  markButton: { flexDirection: 'row', alignItems: 'center', gap: 6, backgroundColor: 'rgba(255,255,255,0.2)', paddingHorizontal: 10, paddingVertical: 6, borderRadius: 10 },
  backButton: { width: 32, height: 32, borderRadius: 16, backgroundColor: 'rgba(255,255,255,0.18)', alignItems: 'center', justifyContent: 'center' },
  markButtonText: { color: colors.text.inverse, fontSize: 13, fontWeight: '600' },
  content: { flex: 1, padding: 16 },
  emptyContainer: { alignItems: 'center', paddingTop: 48, gap: 10 },
  emptyText: { fontSize: 17, fontWeight: '600', color: colors.text.secondary },
  emptySubtext: { fontSize: 13, color: colors.text.muted, textAlign: 'center' },
  item: { backgroundColor: '#fff', borderRadius: 14, padding: 14, marginBottom: 12, shadowColor: '#000', shadowOpacity: 0.04, shadowRadius: 6, elevation: 2 },
  itemUnread: { borderWidth: 1.5, borderColor: colors.primary.main + '66' },
  itemHeader: { flexDirection: 'row', justifyContent: 'space-between', alignItems: 'center', marginBottom: 8 },
  itemType: { fontSize: 12, fontWeight: '700' },
  itemDate: { fontSize: 11, color: colors.text.muted },
  itemMessage: { fontSize: 14, color: colors.text.primary, lineHeight: 20 },
  inviteActions: { flexDirection: 'row', gap: 10, marginTop: 14 },
  acceptBtn: { flex: 1, flexDirection: 'row', alignItems: 'center', justifyContent: 'center', gap: 6, backgroundColor: '#059669', paddingVertical: 10, borderRadius: 10 },
  acceptBtnText: { color: '#fff', fontWeight: '700', fontSize: 14 },
  declineBtn: { flex: 1, alignItems: 'center', justifyContent: 'center', paddingVertical: 10, borderRadius: 10, borderWidth: 1.5, borderColor: '#d1d5db' },
  declineBtnText: { color: '#6b7280', fontWeight: '600', fontSize: 14 },
  btnDisabled: { opacity: 0.5 },
  itemMark: { alignSelf: 'flex-start', marginTop: 10 },
  itemMarkText: { color: colors.primary.main, fontWeight: '600', fontSize: 13 },
});
