import { Link, Stack } from 'expo-router';
import { Text, View } from 'react-native';

export default function NotFoundScreen() {
  return (
    <>
      <Stack.Screen options={{ title: '404', headerShown: true }} />
      <View
        style={{
          flex: 1,
          backgroundColor: '#000',
          justifyContent: 'center',
          alignItems: 'center',
          gap: 12,
        }}
      >
        <Text style={{ color: '#fff' }}>No encontrado</Text>
        <Link href="/">
          <Text style={{ color: '#fff' }}>Inicio</Text>
        </Link>
      </View>
    </>
  );
}
