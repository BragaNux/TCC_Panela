import React, { useEffect, useRef } from 'react';
import { View, Image, Animated, Text } from 'react-native';

type Props = { size?: number; label?: string };

export default function PanelaLoader({ size = 72, label }: Props) {
  const pulse = useRef(new Animated.Value(1)).current;
  const opacity = useRef(new Animated.Value(0.7)).current;

  useEffect(() => {
    Animated.loop(
      Animated.sequence([
        Animated.parallel([
          Animated.timing(pulse, { toValue: 1.12, duration: 700, useNativeDriver: true }),
          Animated.timing(opacity, { toValue: 1, duration: 700, useNativeDriver: true }),
        ]),
        Animated.parallel([
          Animated.timing(pulse, { toValue: 0.92, duration: 700, useNativeDriver: true }),
          Animated.timing(opacity, { toValue: 0.65, duration: 700, useNativeDriver: true }),
        ]),
      ])
    ).start();
  }, []);

  return (
    <View style={{ alignItems: 'center', justifyContent: 'center', gap: 12 }}>
      <Animated.View style={{ transform: [{ scale: pulse }], opacity }}>
        <Image
          source={require('../../assets/logos/panela_icon_sem_fundo_sem_escrita.png')}
          style={{ width: size, height: size, resizeMode: 'contain' }}
        />
      </Animated.View>
      {label ? (
        <Text style={{ fontSize: 14, color: '#6b7280', marginTop: 4 }}>{label}</Text>
      ) : null}
    </View>
  );
}
