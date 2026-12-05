# -*- coding: utf-8 -*-
"""Gera o relatório do trabalho final (PDF, no máximo 12 páginas).

Uso:  python gerar_relatorio.py
Lê:   evidencias/meta.json e evidencias/*.txt (saídas reais dos comandos)
      capturas/*.png (capturas do app; se faltar alguma, aparece um quadro
      indicando qual captura deve ser colocada ali)
Gera: M2_trabalho_final_0032434_HenriqueCandidoIshizaka.pdf
"""
import json
import os

from reportlab.graphics.shapes import Drawing, Rect, String, Line, Polygon
from reportlab.lib import colors
from reportlab.lib.enums import TA_CENTER
from reportlab.lib.pagesizes import A4
from reportlab.lib.styles import ParagraphStyle
from reportlab.lib.units import cm
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
from reportlab.platypus import (
    Image, KeepTogether, PageBreak, Paragraph, Preformatted, SimpleDocTemplate,
    Spacer, Table, TableStyle,
)

BASE = os.path.dirname(os.path.abspath(__file__))
EVID = os.path.join(BASE, 'evidencias')
CAPT = os.path.join(BASE, 'capturas')
OUT = os.path.join(BASE, 'M2_trabalho_final_0032434_HenriqueCandidoIshizaka.pdf')

FONTS = r'C:\Windows\Fonts'
pdfmetrics.registerFont(TTFont('Arial', os.path.join(FONTS, 'arial.ttf')))
pdfmetrics.registerFont(TTFont('Arial-Bold', os.path.join(FONTS, 'arialbd.ttf')))
pdfmetrics.registerFont(TTFont('Arial-Italic', os.path.join(FONTS, 'ariali.ttf')))
pdfmetrics.registerFont(TTFont('Consolas', os.path.join(FONTS, 'consola.ttf')))
pdfmetrics.registerFontFamily('Arial', normal='Arial', bold='Arial-Bold',
                              italic='Arial-Italic', boldItalic='Arial-Bold')

META = json.load(open(os.path.join(EVID, 'meta.json'), encoding='utf-8'))

ROXO = colors.HexColor('#5B21B6')
CINZA = colors.HexColor('#F3F4F6')
BORDA = colors.HexColor('#D1D5DB')

st = {
    'body': ParagraphStyle('body', fontName='Arial', fontSize=9.3, leading=12.6,
                           spaceAfter=4),
    'h1': ParagraphStyle('h1', fontName='Arial-Bold', fontSize=12.5, leading=15,
                         textColor=ROXO, spaceBefore=8, spaceAfter=4),
    'title': ParagraphStyle('title', fontName='Arial-Bold', fontSize=17,
                            leading=21, alignment=TA_CENTER, spaceAfter=4),
    'sub': ParagraphStyle('sub', fontName='Arial', fontSize=10.5, leading=14,
                          alignment=TA_CENTER),
    'cell': ParagraphStyle('cell', fontName='Arial', fontSize=8, leading=10),
    'cellb': ParagraphStyle('cellb', fontName='Arial-Bold', fontSize=8,
                            leading=10),
    'cap': ParagraphStyle('cap', fontName='Arial-Italic', fontSize=7.8,
                          leading=9.6, alignment=TA_CENTER, spaceAfter=6,
                          textColor=colors.HexColor('#374151')),
    'mono': ParagraphStyle('mono', fontName='Consolas', fontSize=6.9,
                           leading=8.2),
}


def P(text, style='body'):
    return Paragraph(text, st[style])


def code(path):
    return f'<font face="Consolas" size="8">{path}</font>'


def table(rows, widths, header=True):
    data = [[P(c, 'cellb' if (header and i == 0) else 'cell') if isinstance(c, str)
             else c for c in r] for i, r in enumerate(rows)]
    t = Table(data, colWidths=widths, repeatRows=1 if header else 0)
    style = [
        ('GRID', (0, 0), (-1, -1), 0.4, BORDA),
        ('VALIGN', (0, 0), (-1, -1), 'TOP'),
        ('LEFTPADDING', (0, 0), (-1, -1), 4),
        ('RIGHTPADDING', (0, 0), (-1, -1), 4),
        ('TOPPADDING', (0, 0), (-1, -1), 2.5),
        ('BOTTOMPADDING', (0, 0), (-1, -1), 2.5),
    ]
    if header:
        style.append(('BACKGROUND', (0, 0), (-1, 0), CINZA))
    t.setStyle(TableStyle(style))
    return t


def evidence(name, max_lines=None, title=None):
    """Saída real de um comando, em caixa monoespaçada."""
    path = os.path.join(EVID, name)
    with open(path, encoding='utf-8', errors='replace') as f:
        lines = [l.rstrip() for l in f.read().splitlines() if l.strip()]
    if max_lines and len(lines) > max_lines:
        head = max_lines // 2
        lines = lines[:head] + ['   [...]'] + lines[-(max_lines - head - 1):]
    lines = [l if len(l) <= 132 else l[:129] + '...' for l in lines]
    pre = Preformatted('\n'.join(lines), st['mono'])
    t = Table([[pre]], colWidths=[17.4 * cm])
    t.setStyle(TableStyle([
        ('BACKGROUND', (0, 0), (-1, -1), colors.HexColor('#111827')),
        ('TEXTCOLOR', (0, 0), (-1, -1), colors.white),
        ('LEFTPADDING', (0, 0), (-1, -1), 6),
        ('TOPPADDING', (0, 0), (-1, -1), 5),
        ('BOTTOMPADDING', (0, 0), (-1, -1), 5),
    ]))
    # Preformatted usa a cor do estilo: força texto claro.
    pre.style = ParagraphStyle('monow', parent=st['mono'],
                               textColor=colors.HexColor('#E5E7EB'))
    return t


def shot(name, label, w=3.9 * cm, h=7.6 * cm):
    """Captura do app; se ainda não existir, um quadro indicando o que falta."""
    path = os.path.join(CAPT, name)
    if os.path.exists(path):
        img = Image(path)
        ratio = min(w / img.imageWidth, h / img.imageHeight)
        img.drawWidth, img.drawHeight = img.imageWidth * ratio, img.imageHeight * ratio
        cell = img
    else:
        d = Drawing(w, h)
        d.add(Rect(0, 0, w, h, strokeColor=colors.HexColor('#9CA3AF'),
                   fillColor=colors.HexColor('#F9FAFB'), strokeDashArray=[3, 2]))
        d.add(String(w / 2, h / 2 + 6, 'CAPTURA', fontName='Arial-Bold',
                     fontSize=8, textAnchor='middle', fillColor=colors.grey))
        d.add(String(w / 2, h / 2 - 6, f'capturas/{name}', fontName='Arial',
                     fontSize=6.5, textAnchor='middle', fillColor=colors.grey))
        cell = d
    return [cell, P(label, 'cap')]


def shots_row(items, caption):
    cols = [shot(*it) for it in items]
    width = 17.4 * cm / len(cols)
    t = Table([[c[0] for c in cols], [c[1] for c in cols]],
              colWidths=[width] * len(cols))
    t.setStyle(TableStyle([('ALIGN', (0, 0), (-1, -1), 'CENTER'),
                           ('VALIGN', (0, 0), (-1, -1), 'MIDDLE')]))
    return KeepTogether([t, P(caption, 'cap')])


def architecture():
    w, h = 17.4 * cm, 5.4 * cm
    d = Drawing(w, h)
    cols = [
        ('View', ['LoginView', 'RegisterView', 'HomeView', 'SearchBooksView',
                  'EmptyLibraryView']),
        ('ViewModel', ['AuthViewModel', 'BookViewModel', 'BookSearchViewModel',
                       'CoverPickerViewModel']),
        ('Repository', ['AuthRepository', 'BookRepository',
                        'OnlineBookRepository']),
        ('Service', ['AuthService', 'BookService', 'BookApiService',
                     'BookCacheService', 'SearchCacheService',
                     'CoverPhotoService']),
        ('Externo', ['Firebase Auth', 'Cloud Firestore', 'Open Library API',
                     'SharedPreferences', 'Câmera / Galeria']),
    ]
    bw, gap = 3.0 * cm, (w - 5 * 3.0 * cm) / 4
    for i, (name, items) in enumerate(cols):
        x = i * (bw + gap)
        d.add(Rect(x, 0.2 * cm, bw, h - 0.4 * cm, rx=6, ry=6,
                   fillColor=colors.HexColor('#EDE9FE') if i < 4 else CINZA,
                   strokeColor=ROXO if i < 4 else colors.grey, strokeWidth=0.8))
        d.add(String(x + bw / 2, h - 0.75 * cm, name, fontName='Arial-Bold',
                     fontSize=9, textAnchor='middle', fillColor=ROXO))
        for j, it in enumerate(items):
            d.add(String(x + bw / 2, h - 1.45 * cm - j * 0.62 * cm, it,
                         fontName='Arial', fontSize=7.2, textAnchor='middle'))
        if i < 4:
            ax, ay = x + bw + 2, h / 2
            d.add(Line(ax, ay, ax + gap - 6, ay, strokeColor=ROXO, strokeWidth=1.2))
            d.add(Polygon([ax + gap - 4, ay, ax + gap - 10, ay + 3,
                           ax + gap - 10, ay - 3], fillColor=ROXO, strokeColor=ROXO))
    return d


def footer(canvas, doc):
    canvas.saveState()
    canvas.setFont('Arial', 7.5)
    canvas.setFillColor(colors.grey)
    canvas.drawString(1.8 * cm, 1.0 * cm,
                      f"Minha Biblioteca — Henrique Cândido Ishizaka — tag {META['tag']} "
                      f"(commit {META['commit_short']})")
    canvas.drawRightString(A4[0] - 1.8 * cm, 1.0 * cm, str(doc.page))
    canvas.restoreState()


def build():
    m = META
    s = []

    # ------------------------------------------------------------------ capa
    s += [
        P('Relatório do trabalho final', 'title'),
        P('Desenvolvimento Mobile II — Aplicação Flutter conectada', 'sub'),
        P('Unilavras — 2º semestre de 2026', 'sub'),
        Spacer(1, 6),
        P('<b>Henrique Cândido Ishizaka</b> — Matrícula 0032434 — Turma 3DESISL', 'sub'),
        P(f"Aplicativo: <b>Minha Biblioteca</b> (Android) — versão {m['version']}", 'sub'),
        P(f"Repositório: {m['repo_url']} — tag <b>{m['tag']}</b> "
          f"(commit {m['commit_short']})", 'sub'),
        Spacer(1, 8),
    ]

    # --------------------------------------------------- 1 produto e autoria
    s += [
        P('1   Produto, fluxo e autoria', 'h1'),
        P('<b>Problema, público e objetivo.</b> Quem lê com frequência costuma guardar a lista '
          'de livros em lugares espalhados (notas do celular, prints, conversas) e perde o '
          'controle do que tem e do que quer ler. O <b>Minha Biblioteca</b> é voltado a '
          'estudantes e leitores que querem organizar a própria coleção em um só lugar: cada '
          'pessoa tem uma conta, cadastra livros (título, autor, descrição e capa opcional), '
          'pesquisa obras na Open Library para adicioná-las e consulta a biblioteca mesmo sem '
          'internet.'),
        P('<b>Fluxo principal.</b> A pessoa cria a conta ou entra com e-mail e senha e vê a '
          'biblioteca ligada ao seu UID no Firestore (estado vazio na primeira vez). Pelo botão '
          '"Adicionar livro" preenche título, autor e descrição e pode tirar uma foto da capa '
          '(câmera, com permissão) ou escolher pela galeria. No menu de cada livro pode editar '
          'ou excluir. Na lupa, pesquisa por título ou autor na Open Library e adiciona um '
          'resultado com um toque. Sem rede, a última cópia da biblioteca aparece com aviso de '
          'modo offline e as escritas ficam bloqueadas. O botão "Sair" encerra a sessão.'),
        P('<b>Escopo.</b> Autenticação e-mail/senha com sessão persistente; CRUD no Firestore '
          'em <font face="Consolas">users/{uid}/books</font> com regras por usuário; pesquisa '
          'na Open Library com tratamento de falhas e cache; cache local da biblioteca por UID; '
          'câmera com permissão e alternativa; testes de unidade, widget, integração e das '
          'regras; CI; APK e AAB assinados. Ficaram como evolução: edição offline com fila de '
          'sincronização, recuperação de senha, versão iOS e publicação na Google Play.'),
        P('<b>Autoria.</b> Trabalho individual de Henrique Cândido Ishizaka. Recursos externos '
          'estão na seção 7. Usei assistentes de IA (ChatGPT, da OpenAI, e Claude, da '
          'Anthropic) como apoio para estruturar código, testes e este relatório; a '
          'configuração do Firebase, as execuções e as verificações descritas foram '
          'conferidas por mim nesta versão.'),
    ]

    # ------------------------------------------------- 2 repositório/versão
    s += [
        P('2   Repositório, versão e reprodução', 'h1'),
        table([
            ['Item', 'Valor'],
            ['Repositório', f"{m['repo_url']} (público)"],
            ['Tag e commit', f"{m['tag']} — commit {m['commit']}"],
            ['Versão do app', f"{m['version']} (versionName {m['version_name']}, versionCode "
                              f"{m['version_code']}), definida em pubspec.yaml"],
            ['Flutter e Dart', m['flutter']],
            ['Build Android', m['android_build']],
            ['Backend', 'Firebase minha-biblioteca-2007: Authentication (e-mail/senha) e Cloud '
                        'Firestore; regras em firestore.rules'],
            ['Testes de regras', 'Firebase Emulator Suite (projeto demo-minha-biblioteca, '
                                 'sem acesso ao projeto real), Node.js + Java 21+'],
        ], [3.4 * cm, 14.0 * cm]),
        P('Tabela 1 — Versão avaliada e ambiente.', 'cap'),
        P('<b>Como reproduzir</b> (os mesmos passos estão no README): (1) '
          f"{code('git clone ' + m['repo_url'] + '.git')} e {code('git checkout ' + m['tag'])}; "
          f"(2) {code('flutter pub get')}, {code('dart format --output=none --set-exit-if-changed .')}, "
          f"{code('flutter analyze')} e {code('flutter test')}; (3) com emulador aberto, "
          f"{code('flutter test integration_test/app_test.dart -d &lt;id&gt;')}; (4) regras: "
          f"{code('cd firestore_rules_test &amp;&amp; npm install &amp;&amp; npm test')}; (5) release: criar "
          f"{code('android/key.properties')} e a chave .jks (fora do Git) e rodar "
          f"{code('flutter build apk --release')} e {code('flutter build appbundle --release')}. "
          f"Os arquivos {code('lib/firebase_options.dart')} e {code('google-services.json')} "
          'estão no repositório porque só identificam o projeto Firebase; quem protege os dados '
          'são as regras. O workflow ' + code('.github/workflows/ci.yml') + ' repete formatação, '
          'análise, testes e regras a cada push.'),
    ]

    # ------------------------------------------------------------ 3 matriz
    s += [
        P('3   Matriz dos 13 critérios', 'h1'),
        table([
            ['Nº', 'Critério', 'Evidência no PDF', 'Arquivos, classes ou regras'],
            ['1', 'Produto e autoria', 'Seção 1; capa', 'README.md'],
            ['2', 'Repositório e reprodução', 'Seção 2; Tab. 1', 'README.md, pubspec.yaml, .github/workflows/ci.yml'],
            ['3', 'Arquitetura MVVM', 'Fig. A; seção 4', 'lib/views, lib/viewmodels, lib/repositories, lib/services, lib/app_dependencies.dart'],
            ['4', 'Estados e recuperação', 'Fig. B; Tab. 3', 'book_viewmodel.dart (LibraryState), book_search_viewmodel.dart (SearchState), home_view.dart'],
            ['5', 'Serviço Web', 'Seção 4; Fig. C; Tab. 3', 'lib/services/book_api_service.dart, online_book_repository.dart'],
            ['6', 'Persistência e offline', 'Fig. D; Tab. 3', 'book_cache_service.dart, search_cache_service.dart, book_repository.dart'],
            ['7', 'Autenticação e sessão', 'Fig. E; seção 5', 'auth_service.dart, auth_repository.dart, auth_viewmodel.dart, main.dart'],
            ['8', 'CRUD no Firestore', 'Fig. F; seção 5', 'book_service.dart, book_repository.dart (users/{uid}/books)'],
            ['9', 'Regras por usuário', 'Tab. 2; Fig. G', 'firestore.rules (linhas 8–16), firestore_rules_test/rules.test.mjs'],
            ['10', 'Recurso nativo', 'Fig. H; seção 6', 'cover_photo_service.dart, cover_picker_viewmodel.dart, AndroidManifest.xml'],
            ['11', 'Testes unitários', 'Tab. 3; Fig. I', 'test/*_viewmodel_test.dart, book_api_service_test.dart, book_repository_test.dart'],
            ['12', 'Widget e integração', 'Tab. 3; Figs. I e J', 'test/home_view_test.dart, login_view_test.dart, integration_test/app_test.dart'],
            ['13', 'Qualidade e release', 'Tab. 4; Fig. K', 'analysis_options.yaml, android/app/build.gradle.kts'],
        ], [0.8 * cm, 3.4 * cm, 3.2 * cm, 10.0 * cm]),
        P('Os caminhos são relativos à raiz do repositório.', 'cap'),
    ]

    # ------------------------------------------------- 4 arquitetura/estados
    s += [
        P('4   Arquitetura, estados e integrações', 'h1'),
        architecture(),
        P('Figura A — Arquitetura MVVM. Cada coluna só depende da coluna à direita.', 'cap'),
        P('<b>Responsabilidades.</b> As Views só desenham o estado e chamam comandos '
          '(<i>loadBooks</i>, <i>saveBook</i>, <i>deleteBook</i>, <i>search</i>, <i>retry</i>, '
          '<i>takePhoto</i>). Nenhuma View importa Firebase, http ou plugin nativo: o usuário '
          'chega como ' + code('AppUser') + ' e a câmera passa pelo ' + code('CoverPickerViewModel') +
          '. Os Repositories juntam servidor e cache; os Services falam com os SDKs. Em ' +
          code('app_dependencies.dart') + ' as dependências reais são montadas e passadas às '
          'Views; nos testes, as mesmas Views recebem versões falsas (' +
          code('test/support/fakes.dart') + '), então nenhum teste acessa rede ou Firebase.'),
        P('<b>Estados.</b> ' + code('LibraryState') + ' (loading, success, empty, error) e ' +
          code('SearchState') + ' (idle, loading, success, empty, error) são calculados no '
          'ViewModel, e a View tem uma tela diferente para cada um. "Tentar novamente" repete o '
          'último comando (' + code('loadBooks') + ' / ' + code('retry') + '). Na pesquisa, cada '
          'requisição recebe um número e respostas antigas são ignoradas.'),
        shots_row([
            ('01_vazio.png', 'Vazio (conta nova)'),
            ('02_loading.png', 'Loading'),
            ('03_erro.png', 'Erro (modo avião)'),
            ('04_recuperado.png', 'Após "Tentar novamente"'),
        ], 'Figura B — Vazio, loading, erro e recuperação (as transições também são verificadas '
           'em home_view_test.dart e book_viewmodel_test.dart).'),
        P('<b>Serviço Web e falhas.</b> O ' + code('BookApiService') + ' faz GET em ' +
          code('openlibrary.org/search.json') + ' pedindo só os campos usados (key, title, '
          'author_name, first_publish_year, cover_i), limite de 15 resultados, User-Agent '
          'próprio e timeout de 12 s. Status diferente de 200 gera exceção; JSON sem a lista '
          '<i>docs</i> gera FormatException; campos ausentes viram "Sem título" / "Autor '
          'desconhecido". O ' + code('OnlineBookRepository') + ' salva cada resposta no cache e, '
          'em caso de falha, devolve o resultado salvo marcado com <i>fromCache</i>. Os casos 200, '
          '503 e JSON inválido são provocados com MockClient (Tabela 3).'),
        shots_row([
            ('05_pesquisa.png', 'Resultado convertido'),
            ('06_pesquisa_vazia.png', 'Pesquisa sem resultado'),
            ('07_pesquisa_cache.png', 'Sem rede: resultado salvo'),
        ], 'Figura C — Serviço Web: título, autor, ano e capa vêm da Open Library.'),
        P('<b>Persistência local e offline.</b> O ' + code('BookCacheService') + ' salva a '
          'biblioteca em JSON no SharedPreferences, na chave ' + code('library_books_&lt;uid&gt;') +
          '. A cópia é substituída a cada leitura confirmada pelo servidor (' +
          code('Source.server') + '), é apagada no logout e descartada se estiver corrompida; a '
          'capa não é copiada. O cache automático do Firestore foi desligado em ' +
          code('main.dart') + ' para que a origem dos dados fique clara. Sem rede, o ' +
          code('BookRepository') + ' devolve o cache com <i>fromCache: true</i>: a tela mostra '
          '"Modo offline" e o ' + code('BookViewModel') + ' bloqueia criar, editar e excluir '
          '(<i>canWrite</i>), o que evita conflitos. As escritas têm timeout de 15 s.'),
        shots_row([
            ('08_offline.png', 'Cache sinalizado'),
            ('09_offline_bloqueado.png', 'Escrita bloqueada'),
        ], 'Figura D — Biblioteca salva exibida sem rede, com aviso de origem.'),
    ]

    # --------------------------------------------- 5 auth, CRUD e regras
    s += [
        P('5   Autenticação, Firestore e segurança', 'h1'),
        P('<b>Sessão.</b> O ' + code('AuthViewModel') + ' valida campos vazios, formato do e-mail '
          'e senha com 6+ caracteres antes de chamar o ' + code('AuthRepository') + ' / ' +
          code('AuthService') + ' (Firebase Auth). Os códigos de erro são traduzidos; senha '
          'errada e e-mail inexistente recebem a mesma mensagem, para não revelar quem tem '
          'conta. Ao abrir o app, ' + code('main.dart') + ' verifica a sessão salva e abre direto '
          'a biblioteca; a ' + code('HomeView') + ' devolve ao login quem não tem sessão. O '
          'logout apaga o cache da conta e limpa a pilha de telas.'),
        shots_row([
            ('10_login_erro.png', 'Senha incorreta'),
            ('11_cadastro.png', 'Cadastro'),
            ('12_home.png', 'Tela protegida'),
            ('13_reaberto.png', 'App reaberto (sessão)'),
        ], 'Figura E — Sessão autenticada (conta fictícia).'),
        P('<b>CRUD.</b> Os livros ficam em ' + code('users/{uid}/books/{bookId}') + ', onde '
          '<i>uid</i> é o UID do Firebase Auth. Criar: ' + code('add()') + ' com createdAt. '
          'Consultar: ' + code("orderBy('createdAt').get(Source.server)") + '. Atualizar: ' +
          code('update()') + ' do documento. Remover: ' + code('delete()') + '. Todas as '
          'operações recebem o UID da sessão; não existe tela que acesse outro caminho.'),
        shots_row([
            ('14_crud_criar.png', 'Criar'),
            ('15_crud_editar.png', 'Atualizar'),
            ('16_crud_excluir.png', 'Remover'),
            ('17_console_uid.png', 'Console: users/{UID}/books'),
        ], 'Figura F — CRUD persistido e ligado ao UID (conferido no console do Firestore).'),
        table([
            ['Linhas', 'O que a regra exige'],
            ['8–11', 'match /users/{userId}/books/{bookId}: read, create, update e delete só se '
                     'request.auth != null e request.auth.uid == userId'],
            ['14–16', 'qualquer outro caminho (/{document=**}): allow read, write: if false'],
        ], [2.0 * cm, 15.4 * cm]),
        P('Tabela 2 — Regras em firestore.rules. Tudo que não está liberado é negado.', 'cap'),
        P('<b>Operação permitida e negada.</b> O arquivo ' +
          code('firestore_rules_test/rules.test.mjs') + ' carrega o mesmo ' +
          code('firestore.rules') + ' no Firestore Emulator e verifica 9 cenários: a dona '
          '(uid-a) lê, lista, cria, atualiza e remove os próprios livros (<b>permitido</b>); '
          'outro usuário (uid-b) e quem não está logado não conseguem ler, listar, criar, '
          'alterar nem apagar no caminho de uid-a, e caminhos fora de users/{uid}/books são '
          'recusados (<b>negado</b>, PERMISSION_DENIED).'),
        evidence('rules_test.txt', max_lines=22),
        P('Figura G — npm test em firestore_rules_test: 9 cenários aprovados (permitidos e negados).',
          'cap'),
    ]

    # ----------------------------------------- 6 nativo, privacidade, testes
    s += [
        P('6   Recurso nativo, privacidade e testes', 'h1'),
        P('<b>Câmera.</b> No formulário do livro, "Câmera" chama o ' + code('CoverPickerViewModel') +
          ', que usa o ' + code('CoverPhotoService') + ': ele pede a permissão CAMERA com o '
          'permission_handler e, se concedida, abre a câmera pelo image_picker. Se negada, a '
          'tela explica e sugere a galeria ou salvar sem capa. Se negada permanentemente, '
          'aparece o atalho "Abrir Configurações do app". A galeria usa o seletor de fotos do '
          'sistema, que não precisa de permissão; cancelar mantém a capa anterior; sem câmera '
          'aparece uma mensagem. O manifesto declara CAMERA com '
          + code('uses-feature required="false"') + '.'),
        shots_row([
            ('18_camera_pedido.png', 'Pedido de permissão'),
            ('19_camera_negada.png', 'Negada: sugere galeria'),
            ('20_camera_bloqueada.png', 'Bloqueada: Configurações'),
            ('21_galeria.png', 'Galeria sem permissão'),
        ], 'Figura H — Câmera, negação e alternativa.'),
        P('<b>Privacidade.</b> A imagem só serve para exibir a capa. Ela é reduzida (600×800, '
          'qualidade 60) e limitada a 400 KB; o arquivo temporário da câmera é apagado logo '
          'após a leitura. A capa fica apenas no documento do próprio livro no Firestore, '
          'protegido pelas regras da seção 5; não é copiada para o cache local e é apagada '
          'junto com o livro ou ao tocar em "Remover capa". Caminhos de arquivo, tokens e '
          'e-mails não vão para logs e as capturas usam contas fictícias.'),
        P('<b>Testes.</b> Unidade e widget usam versões falsas das dependências: não acessam '
          'rede, Firebase nem plugins e não dependem da ordem de execução.'),
        table(META['tests_table'], [5.0 * cm, 1.6 * cm, 1.0 * cm, 9.8 * cm]),
        P(f"Tabela 3 — {m['unit_widget_total']} testes de unidade e widget, "
          '1 jornada de integração e 9 cenários de regras.', 'cap'),
        evidence('flutter_test.txt', max_lines=16),
        P('Figura I — flutter test: todos os testes de unidade e widget aprovados.', 'cap'),
        P('<b>Integração.</b> ' + code('integration_test/app_test.dart') + ' sobe o app completo '
          '(rotas, Views e ViewModels reais) com fontes de dados falsas, para não criar contas '
          'nem documentos no Firebase de produção: login, biblioteca vazia, adicionar livro com '
          'capa da galeria, editar, pesquisar e adicionar da Open Library, excluir, sair e '
          'conferir a volta ao login e a limpeza do cache. Alvo: dispositivo de teste do Flutter '
          '(flutter-tester, Windows 11, Flutter 3.50.1); a tentativa no emulador falhou por falta '
          'de memória do Gradle nesta máquina, e o comando para emulador está no README.'),
        evidence('integration_test.txt', max_lines=10),
        P(f"Figura J — {m['integration_cmd']}: jornada aprovada.", 'cap'),
    ]

    # ------------------------------------------ 7 qualidade, release, fontes
    s += [
        P('7   Qualidade, release e decisões', 'h1'),
        table([
            ['Item', 'Resultado'],
            ['Formatação', 'dart format --output=none --set-exit-if-changed . — ' + m['format']],
            ['Análise estática', 'flutter analyze — ' + m['analyze'] +
             ' (avisos do material.dart resolvidos migrando para o pacote material_ui)'],
            ['Suíte', f"flutter test: {m['unit_widget_total']} aprovados; integração: 1 jornada "
                      'aprovada; regras: 9 cenários aprovados'],
            ['APK', f"build/app/outputs/flutter-apk/app-release.apk, {m['apk_size']} bytes<br/>"
                    f"SHA-256 {m['apk_sha256']}"],
            ['AAB', f"build/app/outputs/bundle/release/app-release.aab, {m['aab_size']} bytes<br/>"
                    f"SHA-256 {m['aab_sha256']}"],
            ['Assinatura', m['signature'] + '. A chave fica fora do repositório; '
                           'key.properties e *.jks estão no .gitignore'],
            ['Identidade', f"Nome Minha Biblioteca, applicationId com.example.meu_primeiro_app, "
                           f"versão {m['version']}"],
            ['Android verificado', m['install']],
        ], [3.2 * cm, 14.2 * cm]),
        P(f"Tabela 4 — Qualidade e release da versão {m['tag']}.", 'cap'),
        evidence('release.txt'),
        P('Figura K — Verificação do release: commit, tamanhos, SHA-256, apksigner, identidade e instalação.', 'cap'),
        shots_row([
            ('22_apk_instalado.png', 'APK instalado'),
            ('23_release_fluxo.png', 'Release: fluxo principal'),
            ('24_versao.png', 'Versão nas Configurações'),
        ], 'APK de release instalado e usado sem a IDE.'),
        P('<b>Decisões técnicas.</b> (1) <i>Offline somente leitura</i>: comparei o cache '
          'automático do Firestore (fila de escritas) com um cache próprio que mostra a origem '
          'dos dados; escolhi o segundo porque deixa claro quando a informação pode estar '
          'desatualizada e não gera conflito de escrita. Consequência: criar, editar e excluir '
          'exigem conexão. (2) <i>Capa no documento do livro</i>: a imagem reduzida (até '
          '400 KB) fica no próprio documento, protegida pelas mesmas regras, o que dispensa o '
          'Firebase Storage (plano pago). (3) <i>applicationId</i>: mantive '
          'com.example.meu_primeiro_app porque ele está registrado no google-services.json; '
          'trocar exige registrar novo app no Firebase — fica como passo antes de publicar na '
          'Play Store. (4) <i>Integração com fakes</i>: evita dependência acidental de produção.'),
        P('<b>Dificuldades e soluções.</b> As regras do Firestore davam "Line 1: Parse error" '
          'porque estavam sendo coladas no Realtime Database; criei o Cloud Firestore e publiquei '
          'as regras no serviço certo. Os testes do BookViewModel falhavam com "No Firebase App '
          '[DEFAULT] has been created" porque o repositório falso criava o serviço real; '
          'passei os serviços a serem criados sob demanda e injetados, o que também permitiu '
          'os testes de widget e integração. O build release falhou com "Keystore file not set '
          'for signing config release" até o key.properties ser preenchido corretamente. O teste de '
          'integração revelou "A TextEditingController was used after being disposed": o formulário '
          'descartava os campos enquanto o diálogo ainda fechava; movi o formulário para o widget '
          'BookFormDialog, que descarta os controllers no próprio dispose. O permission_handler 13 '
          'exigiu compileSdk 37.'),
        P('<b>Fontes e recursos externos.</b> Documentação do Flutter e do Dart '
          '(docs.flutter.dev, dart.dev); Firebase Authentication, Cloud Firestore, Security '
          'Rules e Emulator Suite (firebase.google.com/docs); Open Library Search e Covers API '
          '(openlibrary.org/developers); documentação do apksigner (developer.android.com). '
          'Pacotes: ' + m['packages'] + '. Ícones Material; dados e capas de livros da Open '
          'Library. Assistentes de IA ChatGPT e Claude, como descrito na seção 1. Material das '
          'aulas de Desenvolvimento Mobile II (prof. Luccas Rafael).'),
        P('<b>Declaração final.</b> Declaro que este relatório descreve a versão identificada do '
          'meu projeto, que as fontes e contribuições externas foram informadas e que não '
          'publiquei chaves, senhas, tokens, dados pessoais ou outros segredos.'),
        Spacer(1, 6),
        P('Henrique Cândido Ishizaka', 'sub'),
    ]
    return s


def main():
    doc = SimpleDocTemplate(OUT, pagesize=A4, leftMargin=1.8 * cm, rightMargin=1.8 * cm,
                            topMargin=1.5 * cm, bottomMargin=1.6 * cm,
                            title='M2 trabalho final — Minha Biblioteca',
                            author='Henrique Cândido Ishizaka')
    doc.build(build(), onFirstPage=footer, onLaterPages=footer)
    from reportlab.lib.utils import ImageReader  # noqa: F401
    try:
        import pymupdf
        pages = pymupdf.open(OUT).page_count
    except Exception:
        pages = '?'
    missing = [f for f in sorted(_expected()) if not os.path.exists(os.path.join(CAPT, f))]
    print(f'Gerado: {OUT} ({pages} páginas)')
    if missing:
        print(f'Capturas faltando ({len(missing)}): ' + ', '.join(missing))


def _expected():
    return ['01_vazio.png', '02_loading.png', '03_erro.png', '04_recuperado.png',
            '05_pesquisa.png', '06_pesquisa_vazia.png', '07_pesquisa_cache.png',
            '08_offline.png', '09_offline_bloqueado.png', '10_login_erro.png',
            '11_cadastro.png', '12_home.png', '13_reaberto.png', '14_crud_criar.png',
            '15_crud_editar.png', '16_crud_excluir.png', '17_console_uid.png',
            '18_camera_pedido.png', '19_camera_negada.png', '20_camera_bloqueada.png',
            '21_galeria.png', '22_apk_instalado.png', '23_release_fluxo.png',
            '24_versao.png']


if __name__ == '__main__':
    main()
