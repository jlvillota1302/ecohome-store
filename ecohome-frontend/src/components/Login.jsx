import { useMemo, useState } from 'react';
import { apiRequest } from '../lib/http';

export default function Login({ onLogin }) {
  const [mode, setMode] = useState('login'); // 'login' | 'signup'
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [username, setUsername] = useState('');
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState('');

  const isSignup = mode === 'signup';
  const title = useMemo(
    () => (isSignup ? 'Registro EcoHome Store' : 'Login EcoHome Store'),
    [isSignup]
  );

  async function handleSubmit(e) {
    e.preventDefault();
    if (busy) return;
    setError('');
    setBusy(true);

    try {
      const path = isSignup ? '/auth/signup' : '/auth/login';
      const payload = isSignup
        ? { email, password, username: username || undefined }
        : { email, password };

      const { res, data } = await apiRequest(path, {
        method: 'POST',
        body: JSON.stringify(payload),
      });

      if (!res.ok) {
        setError(data?.message || 'No fue posible autenticar');
        return;
      }

      if (!data?.token) {
        setError('Respuesta inválida del servidor (falta token)');
        return;
      }

      localStorage.setItem('token', data.token);
      onLogin(data.token);
    } catch {
      setError('Error de conexión con el servidor');
    } finally {
      setBusy(false);
    }
  }

  return (
    <div style={{ padding: 24, maxWidth: 520, margin: '0 auto' }}>
      <h2 style={{ marginBottom: 16 }}>{title}</h2>

      <div style={{ display: 'flex', gap: 8, justifyContent: 'center' }}>
        <button
          type="button"
          onClick={() => setMode('login')}
          disabled={busy}
          style={{
            opacity: mode === 'login' ? 1 : 0.7,
            fontWeight: mode === 'login' ? 600 : 400,
          }}
        >
          Login
        </button>
        <button
          type="button"
          onClick={() => setMode('signup')}
          disabled={busy}
          style={{
            opacity: mode === 'signup' ? 1 : 0.7,
            fontWeight: mode === 'signup' ? 600 : 400,
          }}
        >
          Registro
        </button>
      </div>

      <form onSubmit={handleSubmit} style={{ marginTop: 16 }}>
        {isSignup && (
          <>
            <input
              type="text"
              placeholder="Usuario (opcional)"
              value={username}
              onChange={(e) => setUsername(e.target.value)}
              autoComplete="username"
              style={{ width: '100%', padding: 10, marginBottom: 10 }}
            />
          </>
        )}

        <input
          type="email"
          placeholder="Correo"
          value={email}
          onChange={(e) => setEmail(e.target.value)}
          autoComplete="email"
          required
          style={{ width: '100%', padding: 10, marginBottom: 10 }}
        />

        <input
          type="password"
          placeholder="Contraseña"
          value={password}
          onChange={(e) => setPassword(e.target.value)}
          autoComplete={isSignup ? 'new-password' : 'current-password'}
          required
          style={{ width: '100%', padding: 10, marginBottom: 12 }}
        />

        <button type="submit" disabled={busy} style={{ width: '100%' }}>
          {busy ? 'Procesando...' : isSignup ? 'Crear cuenta' : 'Ingresar'}
        </button>
      </form>

      {error && (
        <p style={{ color: 'crimson', marginTop: 12, whiteSpace: 'pre-wrap' }}>
          {error}
        </p>
      )}
    </div>
  );
}