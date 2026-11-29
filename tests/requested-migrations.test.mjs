import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';

const sql = (name) => readFileSync(new URL(`../supabase/migrations/${name}.sql`, import.meta.url), 'utf8');
const statements = (source) => source.replace(/^--.*$/gm, '');

test('la ricerca non modifica lo stato dei clienti contattati', () => {
  const source = statements(sql('20261124100000_ricerca_lead_giro_visite'));
  assert.doesNotMatch(source, /\bset\s+stato\s*=/i);
  assert.match(source, /add column if not exists priorita int/i);
});

test('i nuovi lead hanno soltanto le sei priorità da 32 a 37', () => {
  const source = statements(sql('20261130000000_lead_cittiglio'));
  const priorities = [...source.matchAll(/,\s*(3[2-8]),\s*'di_persona'/g)].map((match) => Number(match[1]));
  assert.deepEqual(priorities, [32, 33, 34, 35, 36, 37]);
});

test('solo Massaro viene esplicitamente spostato tra i rifiutati', () => {
  const source = statements(sql('20261124160000_massaro_rifiutato'));
  assert.match(source, /stato='rifiutato'/);
  assert.match(source, /where nome='Carrozzeria Massaro';/);
  assert.equal((source.match(/update public\.clienti/g) ?? []).length, 1);
});

test('letture e modifiche richiedono l’autorizzazione del gestionale', () => {
  const source = statements(sql('20261130010000_sicurezza_solo_proprietario'));
  assert.match(source, /grant select, insert, update, delete on public\.%I to authenticated/);
  assert.match(source, /for all to authenticated using \(public\.is_gestionale_admin\(\)\) with check \(public\.is_gestionale_admin\(\)\)/);
  assert.match(source, /select exists \(select 1 from public\.gestionale_admin where user_id = auth\.uid\(\)\)/);
});

test('la rimozione riguarda soltanto i due nomi veterinario ancora da contattare', () => {
  const source = statements(sql('20261130020000_veterinario_rimosso'));
  assert.match(source, /where nome in \('Ambulatorio Veterinario Cittiglio', 'Clinica Veterinaria Sasso del Ferro'\)\s+and stato = 'da_contattare'/);
  assert.equal((source.match(/delete from/g) ?? []).length, 1);
});