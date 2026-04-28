import { useEffect, useMemo, useState } from 'react';
import { apiRequest } from '../lib/http';

export default function Products({ token, onGoChat, onLogout }) {
  const [products, setProducts] = useState([]);
  const [stats, setStats] = useState(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');

  const [form, setForm] = useState({ name: '', price: '' });
  const [editingId, setEditingId] = useState(null);
  const [saving, setSaving] = useState(false);

  const isEditing = editingId !== null;
  const submitLabel = useMemo(
    () => (saving ? 'Guardando...' : isEditing ? 'Guardar cambios' : 'Crear producto'),
    [isEditing, saving]
  );

  function resetForm() {
    setForm({ name: '', price: '' });
    setEditingId(null);
  }

  function handleUnauthorized(res, data) {
    if (res?.status === 401) {
      alert(data?.message || 'Sesión expirada. Inicia sesión nuevamente.');
      onLogout?.();
      return true;
    }
    return false;
  }

  async function loadProducts() {
    const { res, data } = await apiRequest('/products', { token });
    if (handleUnauthorized(res, data)) return;
    if (!res.ok) throw new Error(data?.message || 'No fue posible cargar productos');
    setProducts(Array.isArray(data) ? data : []);
  }

  async function loadStats() {
    const { res, data } = await apiRequest('/users/me/stats', { token });
    if (handleUnauthorized(res, data)) return;
    if (!res.ok) throw new Error(data?.message || 'No fue posible cargar estadísticas');
    setStats(data);
  }

  async function submitProduct(e) {
    e.preventDefault();
    if (saving) return;
    setError('');

    const name = form.name.trim();
    const priceNumber = Number(form.price);

    if (!name) {
      setError('El nombre es obligatorio.');
      return;
    }
    if (!Number.isFinite(priceNumber) || priceNumber <= 0) {
      setError('El precio debe ser numérico y mayor que 0.');
      return;
    }

    setSaving(true);
    try {
      const path = isEditing ? `/products/${editingId}` : '/products';
      const method = isEditing ? 'PUT' : 'POST';
      const { res, data } = await apiRequest(path, {
        token,
        method,
        body: JSON.stringify({ name, price: priceNumber }),
      });

      if (handleUnauthorized(res, data)) return;
      if (!res.ok) throw new Error(data?.message || 'No fue posible guardar el producto');

      resetForm();
      await refresh();
    } catch (err) {
      setError(err?.message || 'Error guardando producto');
    } finally {
      setSaving(false);
    }
  }

  async function deleteProduct(product) {
    const ok = confirm(`¿Eliminar el producto #${product.id} (${product.name})?`);
    if (!ok) return;

    setError('');
    try {
      const { res, data } = await apiRequest(`/products/${product.id}`, {
        token,
        method: 'DELETE',
      });
      if (handleUnauthorized(res, data)) return;
      if (!res.ok) throw new Error(data?.message || 'No fue posible eliminar el producto');
      await refresh();
    } catch (err) {
      setError(err?.message || 'Error eliminando producto');
    }
  }

  function startEdit(product) {
    setError('');
    setEditingId(product.id);
    setForm({
      name: product.name ?? '',
      price: String(product.price ?? ''),
    });
  }

  async function refresh() {
    await loadProducts();
    await loadStats();
  }

  useEffect(() => {
    async function loadData() {
      setError('');
      try {
        await refresh();
      } catch (err) {
        setError(err?.message || 'Error cargando información');
      } finally {
        setLoading(false);
      }
    }

    loadData();
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [token]);

  if (loading) return <p style={{ padding: 20 }}>Cargando productos...</p>;

  return (
    <div style={{ padding: 20 }}>
      <h2>
        {stats ? `${stats.username} (${stats.productsCount})` : 'Productos'}
      </h2>

      <div style={{ marginBottom: 20 }}>
        <button onClick={onGoChat}>Ir al chat</button>{' '}
        <button onClick={onLogout}>Cerrar sesión</button>
      </div>

      <div
        style={{
          textAlign: 'left',
          maxWidth: 900,
          margin: '0 auto 18px',
          padding: 14,
          border: '1px solid #ccc',
          borderRadius: 8,
          background: 'rgba(255,255,255,0.04)',
        }}
      >
        <h3 style={{ margin: '0 0 10px' }}>
          {isEditing ? `Editar producto #${editingId}` : 'Nuevo producto'}
        </h3>

        <form onSubmit={submitProduct} style={{ display: 'flex', gap: 10, flexWrap: 'wrap' }}>
          <input
            type="text"
            placeholder="Nombre"
            value={form.name}
            onChange={(e) => setForm((p) => ({ ...p, name: e.target.value }))}
            required
            style={{ flex: '1 1 280px', padding: 10 }}
          />
          <input
            type="number"
            placeholder="Precio"
            value={form.price}
            onChange={(e) => setForm((p) => ({ ...p, price: e.target.value }))}
            min="0"
            step="0.01"
            required
            style={{ width: 180, padding: 10 }}
          />
          <button type="submit" disabled={saving} style={{ minWidth: 160 }}>
            {submitLabel}
          </button>
          {isEditing && (
            <button type="button" onClick={resetForm} disabled={saving}>
              Cancelar
            </button>
          )}
        </form>

        {error && (
          <p style={{ color: 'crimson', marginTop: 10, whiteSpace: 'pre-wrap' }}>{error}</p>
        )}
      </div>

      <table
        border="1"
        cellPadding="10"
        style={{ width: '100%', background: 'white', color: 'black' }}
      >
        <thead>
          <tr>
            <th>ID</th>
            <th>Nombre</th>
            <th>Precio</th>
            <th>Creador</th>
            <th>Acciones</th>
          </tr>
        </thead>
        <tbody>
          {products.map((product) => (
            <tr key={product.id}>
              <td>{product.id}</td>
              <td>{product.name}</td>
              <td>{product.price}</td>
              <td>{product.creator_username || 'Sin creador'}</td>
              <td>
                <button onClick={() => startEdit(product)} disabled={saving} style={{ marginRight: 8 }}>
                  Editar
                </button>
                <button onClick={() => deleteProduct(product)} disabled={saving}>
                  Eliminar
                </button>
              </td>
            </tr>
          ))}
        </tbody>
      </table>
    </div>
  );
}