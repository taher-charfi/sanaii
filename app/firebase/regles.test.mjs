// Tests des règles de sécurité, sur l'émulateur Firestore (voir README).
import { readFileSync } from 'node:fs';
import { test, before, beforeEach, after } from 'node:test';
import {
  initializeTestEnvironment, assertFails as refuse, assertSucceeds as accepte,
} from '@firebase/rules-unit-testing';
import {
  doc, getDoc, getDocs, setDoc, updateDoc, deleteDoc, writeBatch, collection,
  query, where, Timestamp, increment, setLogLevel,
} from 'firebase/firestore';

setLogLevel('silent');
let env;
const heures = (h) => Timestamp.fromMillis(Date.now() + h * 3600e3);

before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'demo-sanai3i',
    firestore: { rules: readFileSync(process.env.REGLES ?? 'firestore.rules', 'utf8') },
  });
});
after(() => env.cleanup());

const anonyme = (uid = 'anon') => env.authenticatedContext(uid).firestore();
const compte = (uid, tel) =>
  env.authenticatedContext(uid, { phone_number: '+216' + tel }).firestore();
const client = () => compte('c1', '60000555');
const client2 = () => compte('c2', '60000556');
const ali = () => compte('ali', '60000101');
const equipe = () => compte('eq', '60000999');

const artisan = (x = {}) => ({
  id: 101, telephone: '60000101', nom: 'Ali', langue: 'fr', metier: 1, zone: 1,
  inscritLe: heures(-1), titre: '', description: '', whatsapp: true, rayonKm: 10,
  specialites: [], photos: [], prestations: [], statutProfil: 'valide',
  motifRefus: '', disponibilite: null, latitude: 36.8, longitude: 10.1, ...x,
});
const contact = (uid, x = {}) => ({
  id: 1, canal: 'appel', date: heures(0), clientId: 5, artisanId: 101,
  issue: 'inconnue', uid, telArtisan: '60000101', ...x,
});
const avis = (uid, x = {}) => ({
  id: 7, clientId: 5, auteur: 'Taher', artisanId: 101, ponctualite: 5, qualite: 4,
  respectPrix: 3, commentaire: 'Bien', date: heures(0), statut: 'publie', reponse: '',
  uid, preuveType: 'contacts', preuveId: 'k1', nbSignalements: 0, ...x,
});
const rdv = (uid, x = {}) => ({
  id: 3, clientId: 5, nomClient: 'Taher', artisanId: 101, date: '2026-12-02T00:00:00.000',
  creneau: 'matin', besoin: '', statut: 'enAttente', uid, telArtisan: '60000101', ...x,
});
const signalement = (uid, d, x = {}) => ({
  id: 9, clientId: 5, cibleType: 'avis', cibleId: 7, motif: 'Publicité',
  date: heures(0), statut: 'ouvert', decision: null, uid, cibleDoc: d, ...x,
});

beforeEach(async () => {
  await env.clearFirestore();
  await env.withSecurityRulesDisabled(async (c) => {
    const d = c.firestore();
    await setDoc(doc(d, 'artisans/101'), artisan());
    await setDoc(doc(d, 'artisans/60000777'), artisan({ id: 60000777, telephone: '60000777', statutProfil: 'enAttente' }));
    await setDoc(doc(d, 'contacts/k1'), contact('c1'));
    await setDoc(doc(d, 'avis/101_c9'), avis('c9'));
    await setDoc(doc(d, 'rendezVous/r1'), rdv('c1'));
  });
});

test('sans connexion, rien n\'est lisible', async () => {
  const d = env.unauthenticatedContext().firestore();
  await refuse(getDoc(doc(d, 'artisans/101')));
  await refuse(getDoc(doc(d, 'avis/101_c9')));
});

test('un visiteur lit les profils validés, pas ceux en attente', async () => {
  const d = anonyme();
  await accepte(getDocs(query(collection(d, 'artisans'), where('statutProfil', '==', 'valide'))));
  await refuse(getDoc(doc(d, 'artisans/60000777')));
  await refuse(getDocs(collection(d, 'artisans')));
  await accepte(getDocs(query(collection(d, 'avis'), where('statut', '==', 'publie'))));
  await refuse(getDocs(collection(d, 'avis')));
});

test('requêtes de chaque session', async () => {
  for (const c of ['contacts', 'rendezVous']) {
    await accepte(getDocs(query(collection(ali(), c), where('telArtisan', '==', '60000101'))));
    await accepte(getDocs(query(collection(client(), c), where('uid', '==', 'c1'))));
    await refuse(getDocs(query(collection(client2(), c), where('uid', '==', 'c1'))));
    await refuse(getDocs(query(collection(client2(), c), where('telArtisan', '==', '60000101'))));
    await accepte(getDocs(collection(equipe(), c)));
  }
  await accepte(getDocs(query(collection(compte('x', '60000777'), 'artisans'), where('telephone', '==', '60000777'))));
  for (const c of ['artisans', 'avis', 'signalements']) await accepte(getDocs(collection(equipe(), c)));
  await accepte(getDocs(query(collection(client(), 'signalements'), where('uid', '==', 'c1'))));
  await refuse(getDocs(collection(client(), 'signalements')));
  await accepte(getDocs(query(collection(anonyme(), 'avis'), where('uid', '==', 'anon'))));
});

test('compte client privé', async () => {
  const c = { id: 5, telephone: '60000555', nom: 'Taher', langue: 'fr', verifie: true };
  await accepte(setDoc(doc(client(), 'clients/c1'), c));
  await refuse(setDoc(doc(client(), 'clients/c1'), { ...c, telephone: '60000556' }));
  await refuse(getDoc(doc(client2(), 'clients/c1')));
  await refuse(getDoc(doc(ali(), 'clients/c1')));
  await refuse(setDoc(doc(anonyme('c1'), 'clients/c1'), c));
});

test('inscription : en attente, un profil par numéro', async () => {
  const d = compte('n', '60000888');
  const a = artisan({ id: 60000888, telephone: '60000888', statutProfil: 'enAttente' });
  await refuse(setDoc(doc(d, 'artisans/60000888'), { ...a, statutProfil: 'valide' }));
  await refuse(setDoc(doc(d, 'artisans/5555'), { ...a, id: 5555 }));
  await refuse(setDoc(doc(client(), 'artisans/60000888'), a));
  await refuse(setDoc(doc(d, 'artisans/60000888'), { ...a, telephone: '60000101' }));
  await accepte(setDoc(doc(d, 'artisans/60000888'), a));
});

test('l\'artisan modifie son profil, pas son statut ni celui des autres', async () => {
  await accepte(updateDoc(doc(ali(), 'artisans/101'), { description: 'Garage' }));
  await refuse(updateDoc(doc(ali(), 'artisans/101'), { telephone: '60000102' }));
  await refuse(updateDoc(doc(client(), 'artisans/101'), { description: 'x' }));
  const m = compte('m', '60000777');
  await refuse(updateDoc(doc(m, 'artisans/60000777'), { statutProfil: 'valide' }));
  await accepte(updateDoc(doc(equipe(), 'artisans/60000777'), { statutProfil: 'refuse', motifRefus: 'x' }));
  await refuse(updateDoc(doc(m, 'artisans/60000777'), { statutProfil: 'valide', motifRefus: '' }));
  await accepte(updateDoc(doc(m, 'artisans/60000777'), { statutProfil: 'enAttente', motifRefus: '' }));
});

test('disponible : profil validé et 24 h au plus', async () => {
  const dispo = (h) => ({ disponibilite: { debut: heures(0), fin: heures(h), active: true } });
  await accepte(updateDoc(doc(ali(), 'artisans/101'), dispo(24)));
  await refuse(updateDoc(doc(ali(), 'artisans/101'), dispo(48)));
  await refuse(updateDoc(doc(compte('m', '60000777'), 'artisans/60000777'), dispo(24)));
});

test('contact : visiteur accepté, en son nom seulement', async () => {
  await accepte(setDoc(doc(anonyme(), 'contacts/k2'), contact('anon')));
  await refuse(setDoc(doc(anonyme(), 'contacts/k3'), contact('c1')));
  await refuse(setDoc(doc(anonyme(), 'contacts/k4'), contact('anon', { telArtisan: '60000777' })));
  await accepte(updateDoc(doc(client(), 'contacts/k1'), { issue: 'joint' }));
  await refuse(updateDoc(doc(client(), 'contacts/k1'), { artisanId: 60000777 }));
  await refuse(updateDoc(doc(ali(), 'contacts/k1'), { issue: 'joint' }));
  await refuse(deleteDoc(doc(ali(), 'contacts/k1')));
});

test('avis : seulement après un contact, un par client', async () => {
  await refuse(setDoc(doc(client2(), 'avis/101_c2'), avis('c2')));
  await refuse(setDoc(doc(anonyme('c1'), 'avis/101_c1'), avis('c1')));
  await refuse(setDoc(doc(client(), 'avis/autre'), avis('c1')));
  await refuse(setDoc(doc(client(), 'avis/101_c1'), avis('c1', { qualite: 6 })));
  await refuse(setDoc(doc(client(), 'avis/101_c1'), avis('c1', { commentaire: 'x'.repeat(301) })));
  await accepte(setDoc(doc(client(), 'avis/101_c1'), avis('c1')));
  await refuse(setDoc(doc(client(), 'avis/101_c1'), avis('c1', { qualite: 1 })));
  await refuse(deleteDoc(doc(client(), 'avis/101_c1')));
  await updateDoc(doc(ali(), 'avis/101_c1'), { reponse: 'Merci' });
  await refuse(updateDoc(doc(ali(), 'avis/101_c1'), { qualite: 5 }));
  await refuse(updateDoc(doc(client2(), 'avis/101_c1'), { reponse: 'x' }));
  await refuse(updateDoc(doc(ali(), 'avis/101_c1'), { statut: 'masque' }));
});

test('avis : contact non abouti refusé, rendez-vous accepté valable', async () => {
  await updateDoc(doc(client(), 'contacts/k1'), { issue: 'nonJoint' });
  await refuse(setDoc(doc(client(), 'avis/101_c1'), avis('c1')));
  const r = avis('c1', { preuveType: 'rendezVous', preuveId: 'r1' });
  await refuse(setDoc(doc(client(), 'avis/101_c1'), r));
  await updateDoc(doc(ali(), 'rendezVous/r1'), { statut: 'accepte' });
  await accepte(setDoc(doc(client(), 'avis/101_c1'), r));
});

test('un artisan ne se note pas', async () => {
  await env.withSecurityRulesDisabled((c) => setDoc(doc(c.firestore(), 'contacts/k5'), contact('ali')));
  await refuse(setDoc(doc(ali(), 'avis/101_ali'), avis('ali', { preuveId: 'k5' })));
});

test('rendez-vous : demande du client, réponse unique de l\'artisan', async () => {
  await accepte(setDoc(doc(client(), 'rendezVous/r2'), rdv('c1')));
  await refuse(setDoc(doc(anonyme('c1'), 'rendezVous/r3'), rdv('c1')));
  await refuse(setDoc(doc(client(), 'rendezVous/r4'), rdv('c1', { statut: 'accepte' })));
  await refuse(updateDoc(doc(client(), 'rendezVous/r1'), { statut: 'accepte' }));
  await refuse(getDoc(doc(client2(), 'rendezVous/r1')));
  await accepte(updateDoc(doc(ali(), 'rendezVous/r1'), { statut: 'refuse' }));
  await refuse(updateDoc(doc(ali(), 'rendezVous/r1'), { statut: 'accepte' }));
});

const signaler = (d, uid, nb, statut) => {
  const b = writeBatch(d);
  b.set(doc(d, `signalements/avis_101_c9_${uid}`), signalement(uid, '101_c9'));
  b.update(doc(d, 'avis/101_c9'), { nbSignalements: nb, statut });
  return b.commit();
};

test('signalement : masqué à deux, un par client', async () => {
  await refuse(updateDoc(doc(client(), 'avis/101_c9'), { nbSignalements: 1 }));
  await refuse(signaler(client(), 'c1', 2, 'masque'));
  await accepte(signaler(client(), 'c1', 1, 'publie'));
  await refuse(signaler(client(), 'c1', 2, 'masque'));
  await refuse(signaler(client2(), 'c2', 2, 'publie'));
  await accepte(signaler(client2(), 'c2', 2, 'masque'));
  await accepte(getDoc(doc(equipe(), 'avis/101_c9')));
  await refuse(getDoc(doc(client(), 'avis/101_c9')));
  await refuse(updateDoc(doc(client(), 'signalements/avis_101_c9_c1'), { statut: 'traite' }));
  await accepte(updateDoc(doc(equipe(), 'signalements/avis_101_c9_c1'), { statut: 'traite', decision: 'ignorer' }));
  await accepte(updateDoc(doc(equipe(), 'avis/101_c9'), { statut: 'publie', nbSignalements: 0 }));
});

test('signalement de profil', async () => {
  const s = signalement('c1', '101', { cibleType: 'profil', cibleId: 101 });
  await accepte(setDoc(doc(client(), 'signalements/profil_101_c1'), s));
  await refuse(setDoc(doc(client(), 'signalements/profil_101_c2'), s));
  await refuse(setDoc(doc(anonyme('c1'), 'signalements/profil_101_c1b'), s));
});

test('l\'équipe charge et nettoie la démonstration', async () => {
  const d = equipe();
  await accepte(setDoc(doc(d, 'artisans/102'), artisan({ id: 102 })));
  await accepte(setDoc(doc(d, 'avis/102_demo1'), avis('demo')));
  await accepte(deleteDoc(doc(d, 'contacts/k1')));
  await refuse(setDoc(doc(client(), 'artisans/103'), artisan({ id: 103 })));
  await refuse(setDoc(doc(d, 'inconnue/x'), { a: increment(1) }));
});
