const pool = require('../config/db');

class ProductModel {
  static baseSelect() {
    return `
      SELECT 
        p.id,
        p.name,
        p.price,
        p.created_at,
        p.updated_at,
        p.created_by,
        json_build_object('username', u.username) AS creator
      FROM products p
      LEFT JOIN users u ON p.created_by = u.id
    `;
  }

  static async getAll() {
    const query = `
      ${this.baseSelect()}
      ORDER BY p.id
    `;
    const { rows } = await pool.query(query);
    return rows;
  }

  static async getById(id) {
    const query = `
      ${this.baseSelect()}
      WHERE p.id = $1
    `;
    const { rows } = await pool.query(query, [id]);
    return rows[0];
  }

  static async create({ name, price, created_by }) {
    const query = `
      WITH inserted AS (
        INSERT INTO products (name, price, created_by)
        VALUES ($1, $2, $3)
        RETURNING *
      )
      ${this.baseSelect()}
      JOIN inserted i ON i.id = p.id
    `;
    const { rows } = await pool.query(query, [name, price, created_by]);
    return rows[0];
  }

  static async update(id, { name, price }) {
    const query = `
      WITH updated AS (
        UPDATE products
        SET name = $1,
            price = $2,
            updated_at = CURRENT_TIMESTAMP
        WHERE id = $3
        RETURNING *
      )
      ${this.baseSelect()}
      JOIN updated up ON up.id = p.id
    `;
    const { rows } = await pool.query(query, [name, price, id]);
    return rows[0];
  }

  static async remove(id) {
    const query = `
      DELETE FROM products
      WHERE id = $1
      RETURNING *
    `;
    const { rows } = await pool.query(query, [id]);
    return rows[0];
  }
}

module.exports = ProductModel;