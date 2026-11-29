-- Lead #38 aggiornato (30/11/2026): l'"Ambulatorio Veterinario Cittiglio" è la Clinica Veterinaria Sasso del Ferro.
-- Dati passati da Erik (ricerca Google) + controllo del sito il 30/11.
update public.clienti set
  nome='Clinica Veterinaria Sasso del Ferro',
  referente='Dott. Giorgio Zappellini',
  telefono='0332 602222',
  email='zappellini.giorgio@libero.it',
  sito_web='https://clinicaveterinariasassodelferro.com/',
  indirizzo='Via Provinciale 65',
  ha_sito=true,
  modalita_contatto='di_persona',
  motivo_modalita='Clinica aperta al pubblico: passare a fine mattina (11–12) o primo pomeriggio, fuori dalle visite. Vicina all''Orologeria (Via Provinciale 61): stesso passaggio.',
  orari='{"Lun": "09:00–12:00, 14:30–18:30", "Mar": "09:00–12:00, 14:30–18:30", "Mer": "09:00–12:00, 14:30–18:30", "Gio": "09:00–12:00, 14:30–18:30", "Ven": "09:00–12:00, 14:30–18:30", "Sab": "09:00–12:30", "Dom": "Chiuso"}'::jsonb,
  da_confermare='Orari: Google dà lun–ven 9–12 / 14:30–18:30, sab 9–12:30; il sito dà anche 10–12 / 15–19 e sab 9–12. Verificare che la scheda Google "Amb. Veterinario" (plus code VMV6+R7) sia la stessa clinica.',
  note=trim(both E'\n' from coalesce(note,'') || E'\n\n' || 'Aggiornato 30/11/2026: Clinica Veterinaria Sasso del Ferro, dott. Giorgio Zappellini. Servizi: medicina interna, chirurgia, radiologia, ecografia, analisi, vaccinazioni, microchip, degenza, visite a domicilio (cani e gatti). Sito WordPress (WPBakery), ultimo aggiornamento gennaio 2023, nessuna prenotazione online, link segnaposto e immagini senza testo alternativo. Email su libero.it. Proposta: restyling con prenotazione visite online + email professionale @dominio + scheda Google completa.'),
  ricerca_il='2026-11-30'
where nome in ('Ambulatorio Veterinario Cittiglio', 'Clinica Veterinaria Sasso del Ferro');
