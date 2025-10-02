import { beforeAll, afterAll } from 'vitest';
import { config } from 'dotenv';
import { execSync } from 'child_process';

// console.log('===== SETUP FILE LOADED =====');

// Load test environment variables
config({ path: '.env.test' });

beforeAll(async () => {
  // console.log('Setting up test database...');
  
  // Push schema to test database (creates tables without migrations)
  try {
    execSync('npx prisma db push --skip-generate', { 
      stdio: 'inherit',
      env: { ...process.env, DATABASE_URL: process.env.DATABASE_URL }
    });
    // console.log('Test database ready');
  } catch (error) {
    console.error('Failed to setup test database:', error);
    throw error;
  }
});

afterAll(async () => {
  // console.log('Cleaning up test database...');
  // Optional: Clean up test data or drop database
});