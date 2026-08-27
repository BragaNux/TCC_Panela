import React from 'react';
import { View, Text, StyleSheet, TextStyle } from 'react-native';

type Props = {
  text: string;
  baseColor?: string;
  baseSize?: number;
};

function renderInline(line: string, keyPrefix: string, baseStyle: TextStyle) {
  const parts = line.split(/(\*\*[^*]+\*\*)/g).filter(Boolean);
  return parts.map((part, i) => {
    if (part.startsWith('**') && part.endsWith('**') && part.length > 4) {
      return (
        <Text key={`${keyPrefix}-${i}`} style={[baseStyle, styles.bold]}>
          {part.slice(2, -2)}
        </Text>
      );
    }
    return (
      <Text key={`${keyPrefix}-${i}`} style={baseStyle}>
        {part}
      </Text>
    );
  });
}

export default function MarkdownText({ text, baseColor = '#374151', baseSize = 14 }: Props) {
  if (!text) return null;
  const baseStyle: TextStyle = { color: baseColor, fontSize: baseSize, lineHeight: baseSize * 1.5 };
  const lines = text.replace(/\r\n/g, '\n').split('\n');

  const blocks: React.ReactNode[] = [];
  let listBuffer: string[] = [];

  const flushList = (key: string) => {
    if (listBuffer.length === 0) return;
    blocks.push(
      <View key={key} style={styles.list}>
        {listBuffer.map((item, i) => (
          <View key={`${key}-${i}`} style={styles.listRow}>
            <Text style={[baseStyle, styles.bullet]}>{'•'}</Text>
            <Text style={[baseStyle, { flex: 1 }]}>{renderInline(item, `${key}-${i}`, baseStyle)}</Text>
          </View>
        ))}
      </View>
    );
    listBuffer = [];
  };

  lines.forEach((rawLine, idx) => {
    const line = rawLine.trim();
    const key = `b-${idx}`;

    if (!line) {
      flushList(`l-${idx}`);
      return;
    }

    const headingMatch = line.match(/^(#{1,3})\s+(.*)$/);
    if (headingMatch) {
      flushList(`l-${idx}`);
      const level = headingMatch[1].length;
      const headingText = headingMatch[2].replace(/\*\*/g, '');
      blocks.push(
        <Text
          key={key}
          style={[
            styles.heading,
            { color: baseColor, fontSize: baseSize + (level === 1 ? 5 : level === 2 ? 3 : 1) },
          ]}
        >
          {headingText}
        </Text>
      );
      return;
    }

    const listMatch = line.match(/^[-*]\s+(.*)$/);
    if (listMatch) {
      listBuffer.push(listMatch[1]);
      return;
    }

    flushList(`l-${idx}`);
    blocks.push(
      <Text key={key} style={[baseStyle, styles.paragraph]}>
        {renderInline(line, key, baseStyle)}
      </Text>
    );
  });
  flushList('l-end');

  return <View>{blocks}</View>;
}

const styles = StyleSheet.create({
  heading: { fontWeight: '700', marginTop: 10, marginBottom: 4 },
  paragraph: { marginBottom: 8 },
  bold: { fontWeight: '700' },
  list: { marginBottom: 8 },
  listRow: { flexDirection: 'row', marginBottom: 4 },
  bullet: { marginRight: 8 },
});
