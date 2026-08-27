import React, { useState } from 'react';
import { View, Text, TouchableOpacity, Modal, ScrollView, StyleSheet } from 'react-native';
import { SafeAreaView } from 'react-native-safe-area-context';
import { Sparkles, X, Maximize2 } from 'lucide-react-native';
import MarkdownText from './MarkdownText';

type Props = {
  title: string;
  content: string;
};

export default function AiResultCard({ title, content }: Props) {
  const [open, setOpen] = useState(false);
  if (!content) return null;

  return (
    <>
      <TouchableOpacity activeOpacity={0.85} onPress={() => setOpen(true)} style={styles.card}>
        <View style={styles.cardHeader}>
          <View style={styles.titleRow}>
            <Sparkles size={16} color="#8b5cf6" />
            <Text style={styles.cardTitle}>{title}</Text>
          </View>
          <Maximize2 size={15} color="#9ca3af" />
        </View>
        <View pointerEvents="none">
          <Text numberOfLines={5} style={styles.preview}>{content.replace(/[#*-]/g, '')}</Text>
        </View>
        <Text style={styles.hint}>Toque para ver na íntegra</Text>
      </TouchableOpacity>

      <Modal visible={open} animationType="slide" onRequestClose={() => setOpen(false)}>
        <SafeAreaView style={styles.modalContainer}>
          <View style={styles.modalHeader}>
            <View style={styles.titleRow}>
              <Sparkles size={18} color="#8b5cf6" />
              <Text style={styles.modalTitle}>{title}</Text>
            </View>
            <TouchableOpacity onPress={() => setOpen(false)} hitSlop={{ top: 10, bottom: 10, left: 10, right: 10 }} style={styles.closeButton}>
              <X size={20} color="#374151" />
            </TouchableOpacity>
          </View>
          <ScrollView contentContainerStyle={styles.modalContent}>
            <MarkdownText text={content} baseSize={15} />
          </ScrollView>
        </SafeAreaView>
      </Modal>
    </>
  );
}

const styles = StyleSheet.create({
  card: {
    backgroundColor: '#faf5ff',
    borderRadius: 14,
    borderWidth: 1,
    borderColor: '#e9d5ff',
    padding: 14,
    marginTop: 12,
  },
  cardHeader: { flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between', marginBottom: 8 },
  titleRow: { flexDirection: 'row', alignItems: 'center', gap: 6 },
  cardTitle: { fontSize: 14, fontWeight: '700', color: '#6d28d9' },
  preview: { fontSize: 13, color: '#4b5563', lineHeight: 19 },
  hint: { fontSize: 11, color: '#a78bfa', marginTop: 8, fontWeight: '600' },
  modalContainer: { flex: 1, backgroundColor: '#fff' },
  modalHeader: {
    flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between',
    paddingHorizontal: 16, paddingVertical: 14, borderBottomWidth: 1, borderBottomColor: '#f3f4f6',
  },
  modalTitle: { fontSize: 17, fontWeight: '700', color: '#111827' },
  closeButton: { width: 32, height: 32, borderRadius: 16, alignItems: 'center', justifyContent: 'center', backgroundColor: '#f3f4f6' },
  modalContent: { padding: 20 },
});
