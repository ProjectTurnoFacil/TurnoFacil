import pg from 'pg';

const { Pool } = pg;
pg.types.setTypeParser(20, Number);
let pool;

function getPool() {
  if (!pool) {
    const connectionString = process.env.SUPABASE_DB_URL || process.env.DATABASE_URL;
    if (!connectionString) {
      throw new Error('Configura SUPABASE_DB_URL con la cadena de conexión PostgreSQL de Supabase.');
    }

    pool = new Pool({
      connectionString,
      ssl: { rejectUnauthorized: false },
      max: Number(process.env.DB_POOL_SIZE) || (process.env.VERCEL ? 1 : 10),
      idleTimeoutMillis: 10000,
      connectionTimeoutMillis: 10000
    });

    pool.on('error', (error) => {
      console.error('Unexpected Supabase PostgreSQL connection error:', error);
    });
  }

  return pool;
}

export const db = {
  prepare(sql) {
    let placeholderIndex = 0;
    const postgresSql = sql.replace(/\?/g, () => `$${++placeholderIndex}`);

    return {
      async get(...params) {
        const result = await getPool().query(postgresSql, params);
        return result.rows[0];
      },
      async all(...params) {
        const result = await getPool().query(postgresSql, params);
        return result.rows;
      },
      async run(...params) {
        return getPool().query(postgresSql, params);
      }
    };
  }
};

export async function initDatabase() {
  const database = getPool();
  await database.query('SELECT 1');
  const result = await database.query(`
    SELECT
      to_regclass('public.businesses') AS businesses,
      to_regclass('public.services') AS services,
      to_regclass('public.users') AS users,
      to_regclass('public.tickets') AS tickets,
      to_regclass('public.inventory') AS inventory,
      to_regclass('public.platform_transactions') AS platform_transactions,
      to_regclass('public.ticket_history') AS ticket_history
  `);

  const missingTables = Object.entries(result.rows[0])
    .filter(([, table]) => !table)
    .map(([name]) => name);

  if (missingTables.length > 0) {
    throw new Error(
      `Faltan tablas en Supabase: ${missingTables.join(', ')}. ` +
      'Ejecuta backend/schema.sql en el SQL Editor de Supabase.'
    );
  }

  console.log('[TurnoFácil] Conexión a Supabase PostgreSQL lista.');
}
