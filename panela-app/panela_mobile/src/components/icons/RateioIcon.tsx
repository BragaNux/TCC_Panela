import React from 'react';
import { Image } from 'react-native';

interface RateioIconProps {
  size?: number;
  color?: string;
  strokeWidth?: number;
}

export function RateioIcon({ size = 24, color = '#000' }: RateioIconProps) {
  return (
    <Image
      source={require('../../../assets/icons/rateio.png')}
      style={{ width: size, height: size, tintColor: color }}
      resizeMode="contain"
    />
  );
}
