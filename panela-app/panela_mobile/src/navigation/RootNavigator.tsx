import React, { useEffect, useRef } from 'react';
import { View, Text, Platform, Animated } from 'react-native';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import { createNativeStackNavigator } from '@react-navigation/native-stack';
import { createBottomTabNavigator } from '@react-navigation/bottom-tabs';
import LoginScreen from '../screens/LoginScreen';
import RegisterScreen from '../screens/RegisterScreen';
import ForgotPasswordScreen from '../screens/ForgotPasswordScreen';
import DashboardScreen from '../screens/DashboardScreen';
import GroupsListScreen from '../screens/GroupsListScreen';
import CreateGroupScreen from '../screens/CreateGroupScreen';
import GroupDetailScreen from '../screens/GroupDetailScreen';
import AddExpenseScreen from '../screens/AddExpenseScreen';
import ExpensesSummaryScreen from '../screens/ExpensesSummaryScreen';
import FinalizedGroupScreen from '../screens/FinalizedGroupScreen';
import AddMemberScreen from '../screens/AddMemberScreen';
import RateioScreen from '../screens/RateioScreen';
import ProfileScreen from '../screens/ProfileScreen';
import FriendsScreen from '../screens/FriendsScreen';
import FriendDetailScreen from '../screens/FriendDetailScreen';
import NotificationsScreen from '../screens/NotificationsScreen';
import { useAuthStore } from '../store/auth';
import { useNotificationsStore } from '../store/notifications';
import { Home, Users, PlusCircle, UserRound } from 'lucide-react-native';
import { RateioIcon } from '../components/icons/RateioIcon';

const Stack = createNativeStackNavigator();
const Tabs = createBottomTabNavigator();

const PRIMARY = '#059669';
const TAB_BG = '#ffffff';

function TabIcon({ Icon, focused, label }: { Icon: any; focused: boolean; label: string }) {
  const scale = useRef(new Animated.Value(focused ? 1 : 0.9)).current;
  const pillScale = useRef(new Animated.Value(focused ? 1 : 0.6)).current;
  const pillOpacity = useRef(new Animated.Value(focused ? 1 : 0)).current;

  useEffect(() => {
    Animated.parallel([
      Animated.spring(scale, { toValue: focused ? 1 : 0.9, useNativeDriver: true, friction: 6, tension: 90 }),
      Animated.spring(pillScale, { toValue: focused ? 1 : 0.6, useNativeDriver: true, friction: 6, tension: 90 }),
      Animated.timing(pillOpacity, { toValue: focused ? 1 : 0, duration: 180, useNativeDriver: true }),
    ]).start();
  }, [focused]);

  return (
    <View style={{ alignItems: 'center', justifyContent: 'center', paddingTop: 4, width: 58 }}>
      <Animated.View
        style={{
          position: 'absolute',
          top: -4,
          width: 42,
          height: 28,
          borderRadius: 14,
          backgroundColor: `${PRIMARY}1F`,
          opacity: pillOpacity,
          transform: [{ scale: pillScale }],
        }}
      />
      <Animated.View style={{ transform: [{ scale }] }}>
        <Icon size={22} color={focused ? PRIMARY : '#9ca3af'} strokeWidth={focused ? 2.3 : 1.8} />
      </Animated.View>
      <Text
        style={{
          fontSize: 10,
          marginTop: 2,
          fontWeight: focused ? '700' : '500',
          color: focused ? PRIMARY : '#9ca3af',
        }}
      >
        {label}
      </Text>
    </View>
  );
}

function CreateGroupTabIcon() {
  const pulse = useRef(new Animated.Value(1)).current;

  useEffect(() => {
    const loop = Animated.loop(
      Animated.sequence([
        Animated.timing(pulse, { toValue: 1.1, duration: 900, useNativeDriver: true }),
        Animated.timing(pulse, { toValue: 1, duration: 900, useNativeDriver: true }),
      ])
    );
    loop.start();
    return () => loop.stop();
  }, []);

  return (
    <Animated.View
      style={{
        width: 48,
        height: 48,
        borderRadius: 24,
        backgroundColor: PRIMARY,
        alignItems: 'center',
        justifyContent: 'center',
        marginBottom: Platform.OS === 'ios' ? 12 : 8,
        shadowColor: PRIMARY,
        shadowOffset: { width: 0, height: 4 },
        shadowOpacity: 0.35,
        shadowRadius: 8,
        elevation: 6,
        transform: [{ scale: pulse }],
      }}
    >
      <PlusCircle size={26} color="#ffffff" strokeWidth={2} />
    </Animated.View>
  );
}

function MainTabs() {
  const { unreadCount } = useNotificationsStore();
  const insets = useSafeAreaInsets();
  const bottomPad = Math.max(insets.bottom, Platform.OS === 'ios' ? 22 : 8);

  return (
    <Tabs.Navigator
      screenOptions={{
        headerShown: false,
        tabBarShowLabel: false,
        tabBarStyle: {
          backgroundColor: TAB_BG,
          borderTopColor: '#e5e7eb',
          borderTopWidth: 1,
          height: 56 + bottomPad,
          paddingBottom: bottomPad,
          paddingTop: 4,
          shadowColor: '#000',
          shadowOffset: { width: 0, height: -2 },
          shadowOpacity: 0.06,
          shadowRadius: 8,
          elevation: 12,
        },
        tabBarActiveTintColor: PRIMARY,
        tabBarInactiveTintColor: '#9ca3af',
      }}
    >
      <Tabs.Screen
        name="Dashboard"
        component={DashboardScreen}
        options={{
          tabBarIcon: ({ focused }) => <TabIcon Icon={Home} focused={focused} label="Início" />,
          tabBarBadge: unreadCount > 0 ? unreadCount : undefined,
          tabBarBadgeStyle: { backgroundColor: '#ef4444', fontSize: 10, minWidth: 16, height: 16 },
        }}
      />
      <Tabs.Screen
        name="Grupos"
        component={GroupsListScreen}
        options={{
          tabBarIcon: ({ focused }) => <TabIcon Icon={Users} focused={focused} label="Grupos" />,
        }}
      />
      <Tabs.Screen
        name="CriarGrupo"
        component={CreateGroupScreen}
        options={{
          tabBarIcon: () => <CreateGroupTabIcon />,
        }}
      />
      <Tabs.Screen
        name="Amigos"
        component={FriendsScreen}
        options={{
          tabBarIcon: ({ focused }) => <TabIcon Icon={UserRound} focused={focused} label="Amigos" />,
        }}
      />
      <Tabs.Screen
        name="Rateio"
        component={RateioScreen}
        options={{
          tabBarIcon: ({ focused }) => <TabIcon Icon={RateioIcon} focused={focused} label="Rateio" />,
        }}
      />
    </Tabs.Navigator>
  );
}

export function RootNavigator() {
  const { token } = useAuthStore();
  return (
    <Stack.Navigator screenOptions={{ headerShown: false }}>
      {!token ? (
        <>
          <Stack.Screen name="Login" component={LoginScreen} />
          <Stack.Screen name="Registro" component={RegisterScreen} />
          <Stack.Screen name="EsqueciSenha" component={ForgotPasswordScreen} options={{ title: 'Esqueci a Senha' }} />
        </>
      ) : (
        <>
          <Stack.Screen name="Main" component={MainTabs} />
          <Stack.Screen name="Grupo" component={GroupDetailScreen} />
          <Stack.Screen
            name="DespesaDetalhe"
            component={require('../screens/ExpenseDetailScreen').default}
            options={{ animation: 'fade' }}
          />
          <Stack.Screen name="Despesa" component={AddExpenseScreen} />
          <Stack.Screen name="Resumo" component={ExpensesSummaryScreen} />
          <Stack.Screen name="Finalizado" component={FinalizedGroupScreen} />
          <Stack.Screen name="Membro" component={AddMemberScreen} />
          <Stack.Screen name="Perfil" component={ProfileScreen} options={{ title: 'Meu Perfil' }} />
          <Stack.Screen name="AmigoDetalhe" component={FriendDetailScreen} />
          <Stack.Screen name="Notificacoes" component={NotificationsScreen} />
        </>
      )}
    </Stack.Navigator>
  );
}
