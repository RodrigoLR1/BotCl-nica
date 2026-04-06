const fs = require('fs');
const { Client } = require('pg');
require('dotenv').config();

async function runSchema() {
  const connectionString = process.env.DATABASE_URL;
  if (!connectionString) {
    console.error("No DATABASE_URL found in .env");
    process.exit(1);
  }

  console.log("Connecting to Supabase...");
  const client = new Client({
    connectionString,
  });

  try {
    await client.connect();
    console.log("Connected successfully.");

    const schema = fs.readFileSync('db/schema.sql', 'utf8');
    console.log("Executing schema script...");
    await client.query(schema);
    console.log("Schema applied successfully.");

  } catch (err) {
    console.error("Error applying schema:", err);
  } finally {
    await client.end();
  }
}

runSchema();
