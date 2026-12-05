# O que falta para a entrega (prazo 04/12/2026 23h59)

O PDF já está gerado em `M2_trabalho_final_0032434_HenriqueCandidoIshizaka.pdf`.
Os quadros tracejados "CAPTURA" são as imagens que só podem ser tiradas com a
conta real do Firebase (login, CRUD, console). Use uma **conta fictícia**
(ex.: `leitor.teste@example.com`).

## 1. Publicar o código (obrigatório — o PDF cita a tag v1.1.0)

No PC do Henrique (com acesso ao GitHub), dentro de `meu_primeiro_app`:

```powershell
git push origin main
git push origin v1.1.0
```

Depois conferir em https://github.com/ishizaka01/minha-biblioteca-flutter/tags
que a tag `v1.1.0` aponta para o commit `0ce7846`.

## 2. Capturas (salvar como PNG em `relatorio/capturas/` com estes nomes)

Rode o app (`flutter run` ou o APK) e capture (no emulador: botão de câmera
da barra lateral; no celular: print):

| Arquivo | O que mostrar |
|---|---|
| 01_vazio.png | Conta nova logada: "Sua biblioteca está vazia" |
| 02_loading.png | Spinner ao abrir (emulador: rede "GSM" em Extended controls > Cellular) |
| 03_erro.png | Modo avião + pesquisar um termo nunca pesquisado: tela de erro com "Tentar novamente" |
| 04_recuperado.png | Desligar o modo avião e tocar em "Tentar novamente": resultados aparecem |
| 05_pesquisa.png | Lupa > pesquisar "dom casmurro" com resultados |
| 06_pesquisa_vazia.png | Pesquisar algo sem resultado ("xyzxyzxyz") |
| 07_pesquisa_cache.png | Modo avião + repetir "dom casmurro": aviso "Sem conexão: exibindo resultados salvos" |
| 08_offline.png | Com livros salvos, modo avião, reabrir: faixa laranja "Modo offline" |
| 09_offline_bloqueado.png | Em modo offline tocar "Adicionar livro": aviso "somente leitura" |
| 10_login_erro.png | Login com senha errada: "E-mail ou senha incorretos." |
| 11_cadastro.png | Tela "Criar conta" preenchida |
| 12_home.png | Biblioteca com livros (tela protegida) |
| 13_reaberto.png | Fechar o app e abrir de novo: entra direto na biblioteca |
| 14_crud_criar.png | Formulário "Adicionar livro" preenchido |
| 15_crud_editar.png | Formulário "Editar livro" |
| 16_crud_excluir.png | Diálogo "Excluir livro" |
| 17_console_uid.png | Console Firebase > Firestore: `users/<UID>/books/...` + Authentication mostrando o mesmo UID |
| 18_camera_pedido.png | Tocar "Câmera": diálogo de permissão do Android |
| 19_camera_negada.png | Negar: mensagem sugerindo a galeria |
| 20_camera_bloqueada.png | Negar de novo: botão "Abrir Configurações do app" |
| 21_galeria.png | Capa escolhida pela galeria |
| 23_release_fluxo.png | APK de release logado mostrando a biblioteca |
| 24_versao.png | Configurações > Apps > Minha Biblioteca mostrando versão 1.1.0 |

Para repetir a negação da câmera: Configurações > Apps > Minha Biblioteca >
Permissões > Câmera > "Perguntar sempre"/"Não permitir".

## 3. Regerar o PDF com as capturas

```powershell
cd "C:\Users\User\Documents\Henrique Trabalho Mobil\relatorio"
python gerar_relatorio.py
```

O script lista as capturas que ainda faltam. Abra o PDF e confira que tem no
máximo 12 páginas e que tudo está legível antes de enviar.

## 4. Chave de assinatura (IMPORTANTE)

Foi criada uma chave nova neste PC: `C:\Users\User\minha-biblioteca-keys\upload-keystore.jks`.
A senha está só em `meu_primeiro_app\android\key.properties` (fora do Git).
**Faça backup dos dois arquivos** — sem eles não é possível assinar
atualizações com o mesmo certificado. A configuração antiga do Henrique foi
preservada em `android\key.properties.original-ishizaka`.
