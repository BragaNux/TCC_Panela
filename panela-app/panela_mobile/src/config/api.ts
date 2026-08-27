import { Platform } from 'react-native';
import { getManualApiUrl } from './api.config';

// Configurações de IP para diferentes cenários
const getApiUrl = () => {
  // OPÇÃO 1: Variável de ambiente (tem prioridade sobre tudo)
  if (process.env.EXPO_PUBLIC_API_URL) {
    let envUrl = process.env.EXPO_PUBLIC_API_URL as string;
    if (Platform.OS === 'android' && envUrl.includes('localhost')) {
      envUrl = envUrl.replace('localhost', '10.0.2.2');
    }
    console.log('🌍 Usando variável de ambiente:', envUrl);
    return envUrl;
  }

  // OPÇÃO 2: Build de produção (APK instalado, sem Metro/dev server)
  // __DEV__ é false em qualquer build de release — celular físico precisa
  // da URL pública, já que 10.0.2.2/localhost só existem em emuladores.
  if (!__DEV__) {
    const manualUrl = getManualApiUrl();
    console.log('🚀 Build de produção, usando:', manualUrl);
    return manualUrl;
  }

  // OPÇÃO 3: Desenvolvimento (Metro/expo start) — heurística por plataforma
  if (Platform.OS === 'android') {
    console.log('📱 Dev no Android (emulador), usando 10.0.2.2');
    return 'http://10.0.2.2:8080/api';
  }
  console.log('📱 Dev, usando localhost');
  return 'http://localhost:8080/api';
};

export const API_URL = getApiUrl();

// Debug detalhado
console.log('🌐 === CONFIGURAÇÃO DA API ===');
console.log('📍 API URL:', API_URL);
console.log('📱 Platform:', Platform.OS);
console.log('🛠️ __DEV__:', __DEV__);
console.log('🌍 EXPO_PUBLIC_API_URL:', process.env.EXPO_PUBLIC_API_URL);
console.log('==============================');
