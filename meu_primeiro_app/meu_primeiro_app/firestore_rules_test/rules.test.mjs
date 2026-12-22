// Testes das regras do Firestore (firestore.rules) no Emulator Suite.
// Projeto "demo-*": o emulador não acessa nenhum projeto real do Firebase.
import { readFileSync } from 'node:fs';
import { test, before, after, beforeEach } from 'node:test';
import {
  initializeTestEnvironment,
  assertSucceeds,
  assertFails,
} from '@firebase/rules-unit-testing';
import {
  doc, getDoc, setDoc, updateDoc, deleteDoc, collection, getDocs, addDoc,
} from 'firebase/firestore';

let env;

before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'demo-minha-biblioteca',
    firestore: {
      rules: readFileSync(new URL('../firestore.rules', import.meta.url), 'utf8'),
      host: '127.0.0.1',
      port: 8080,
    },
  });
});

after(async () => env.cleanup());

beforeEach(async () => {
  await env.clearFirestore();
  // Livro fictício da usuária A, criado sem passar pelas regras.
  await env.withSecurityRulesDisabled(async (ctx) => {
    await setDoc(doc(ctx.firestore(), 'users/uid-a/books/livro-1'), {
      title: 'Dom Casmurro', author: 'Machado de Assis', description: '',
    });
  });
});

const db = (uid) => env.authenticatedContext(uid).firestore();
const anon = () => env.unauthenticatedContext().firestore();

test('PERMITIDO: dona lê o próprio livro', async () => {
  await assertSucceeds(getDoc(doc(db('uid-a'), 'users/uid-a/books/livro-1')));
});

test('PERMITIDO: dona lista a própria coleção', async () => {
  await assertSucceeds(getDocs(collection(db('uid-a'), 'users/uid-a/books')));
});

test('PERMITIDO: dona cria, atualiza e remove (CRUD)', async () => {
  const a = db('uid-a');
  const ref = await assertSucceeds(addDoc(collection(a, 'users/uid-a/books'), {
    title: 'Novo', author: 'Autor', description: '',
  }));
  await assertSucceeds(updateDoc(ref, { title: 'Editado' }));
  await assertSucceeds(deleteDoc(ref));
});

test('NEGADO: outro usuário lê o livro da A', async () => {
  await assertFails(getDoc(doc(db('uid-b'), 'users/uid-a/books/livro-1')));
});

test('NEGADO: outro usuário lista a coleção da A', async () => {
  await assertFails(getDocs(collection(db('uid-b'), 'users/uid-a/books')));
});

test('NEGADO: outro usuário altera ou apaga o livro da A', async () => {
  const ref = doc(db('uid-b'), 'users/uid-a/books/livro-1');
  await assertFails(updateDoc(ref, { title: 'Invadido' }));
  await assertFails(deleteDoc(ref));
});

test('NEGADO: outro usuário cria livro no caminho da A', async () => {
  await assertFails(setDoc(doc(db('uid-b'), 'users/uid-a/books/x'), { title: 'X' }));
});

test('NEGADO: sem login não lê nem escreve', async () => {
  await assertFails(getDoc(doc(anon(), 'users/uid-a/books/livro-1')));
  await assertFails(setDoc(doc(anon(), 'users/uid-a/books/y'), { title: 'Y' }));
});

test('NEGADO: caminho fora de users/{uid}/books', async () => {
  await assertFails(setDoc(doc(db('uid-a'), 'outros/doc'), { a: 1 }));
  await assertFails(getDoc(doc(db('uid-a'), 'users/uid-a')));
});
