-- 30/11/2026: lead veterinario scartato da Erik (Clinica Veterinaria Sasso del Ferro: ha già un sito
-- curato, proposta poco credibile). Se la riga era già stata inserita, la tolgo.
delete from public.clienti
 where nome in ('Ambulatorio Veterinario Cittiglio', 'Clinica Veterinaria Sasso del Ferro')
   and stato = 'da_contattare';
