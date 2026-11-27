<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/header-dark.svg">
    <img src="assets/header-light.svg" alt="rootstock: uma raiz, todos os agentes. Desenho em ASCII de um tronco enraizado com três ramos enxertados." width="860">
  </picture>
</p>

<p align="center">
  <a href="https://github.com/raffmcosta/rootstock/generate"><img src="https://img.shields.io/badge/usar-template-2da44e?style=flat&labelColor=555d66" alt="Usar este template" height="24"></a>
  <a href="#o-que-chega-aonde"><img src="https://img.shields.io/badge/agentes-Claude_Code_%C2%B7_Codex_%C2%B7_Gemini_CLI-24292f?style=flat&labelColor=555d66" alt="Agentes: Claude Code, Codex, Gemini CLI" height="24"></a>
  <a href="#requisitos"><img src="https://img.shields.io/badge/plataforma-macOS_%C2%B7_Linux-24292f?style=flat&labelColor=555d66" alt="Plataforma: macOS e Linux" height="24"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/licen%C3%A7a-MIT-24292f?style=flat&labelColor=555d66&logo=github&logoColor=white" alt="Licença: MIT" height="24"></a>
  <a href="README.md"><img src="https://img.shields.io/badge/read-English-24292f?style=flat&labelColor=555d66" alt="Read in English" height="24"></a>
</p>


# Suas skills, onde quer que o seu agente rode

As skills de um agente moram numa pasta do seu computador. Mais ninguém enxerga essa pasta: nem os outros agentes instalados, nem a sua conta na nuvem. Uma skill escrita hoje cedo no Claude Code não existe para o Codex, no chat web, no app do celular nem numa sessão na nuvem.

O rootstock é um modelo de repositório que resolve isso sem instalar nada. As suas skills e instruções ficam num repositório git. No computador, Claude Code, Codex e Gemini CLI o leem por symlinks. Onde o seu disco não chega, o sistema de plugins do próprio fornecedor o puxa do GitHub.

Não há daemon, serviço de sincronização nem CLI em que confiar. É git, symlinks, quatro scripts de shell curtos e os manifestos de plugin que cada fornecedor já espera.

## Da mesa para o celular

O celular é onde isso mais importa, e onde symlinks não ajudam. O app do Claude no celular não tem acesso ao seu computador. Ele roda as skills guardadas na sua conta, então levar uma skill ao celular significa levá-la à conta.

O rootstock faz isso pelo marketplace de plugins do claude.ai. Você adiciona o repositório à conta uma vez. Depois o caminho é curto:

1. Você escreve ou edita uma skill na mesa e roda `git push`.
2. A conta lê o repositório no GitHub.
3. A skill está no app do celular, no chat web e nas sessões na nuvem, com o computador desligado.

Dois limites para conhecer antes de contar com isso. Uma skill que chama um programa instalado no computador carrega no celular, mas não executa lá. E o tempo que a conta leva para refletir um push não está documentado, então uma mudança pode demorar a aparecer.

Essa rota está confirmada para o Claude e, até o momento, é a única. Na OpenAI o marketplace funciona no computador, no Codex e no app desktop do ChatGPT, mas o plugin não aparece no app do ChatGPT no celular (testado em novembro de 2026). No Google não há rota para o app do Gemini. A tabela em [O que chega aonde](#o-que-chega-aonde) tem os detalhes.

## Como as peças se encaixam

Na enxertia, o porta-enxerto (rootstock) é a planta enraizada que recebe várias variedades enxertadas. Aqui o repositório é a raiz, e cada agente é um enxerto.

```
                          ~/rootstock   (um repositório git)
                         /                                  \
                 symlinks                                    git push
                    |                                           |
   NO SEU COMPUTADOR                        ONDE O SEU DISCO NÃO CHEGA
   -------------------------------          ----------------------------------
   Claude Code    ~/.claude                 claude.ai   chat web, app desktop,
   Codex          ~/.agents/skills                      app do celular, nuvem
   Gemini CLI     ~/.agents/skills
                                            puxado do GitHub pelo marketplace
   vale assim que você salva                de plugins do próprio fornecedor
```

Um repositório, dois transportes: links onde há disco, marketplace onde não há.


## O que chega aonde

| Lugar | Claude | OpenAI | Google |
|---|---|---|---|
| Seu computador | `link.sh` | `link.sh` | `link.sh` |
| Outra máquina | clone e `link.sh` | marketplace | extensão |
| Chat na web e no celular | marketplace | não chega ao celular (testado) | sem rota |

Uma regra impede que isso vire duplicata: **uma rota por lugar**. Na máquina em que você rodou o `link.sh`, os agentes já leem o repositório pelos symlinks. Adicionar ali o mesmo repositório como plugin ou extensão faz cada skill aparecer duas vezes. Use a rota de marketplace onde os symlinks não chegam: a conta, o celular, um servidor, uma segunda máquina onde você prefere não clonar.

### Quanta certeza temos

O `scripts/init.sh` grava o manifesto que cada fornecedor espera. Duas das três rotas foram usadas na prática.

| Fornecedor | Manifesto no repositório | O que alcança | Estado |
|---|---|---|---|
| Anthropic | `.claude-plugin/marketplace.json`, `.claude-plugin/plugin.json` | Chat do claude.ai na web, no desktop e no celular, e sessões na nuvem | Em uso |
| OpenAI | `.codex-plugin/plugin.json`, `.agents/plugins/marketplace.json` | Codex CLI e app desktop do ChatGPT, em qualquer máquina | Confirmado no computador. Não chega ao app do celular |
| Google | `gemini-extension.json` | Gemini CLI, em qualquer máquina | Escrito a partir da documentação, sem confirmação em uso |

### O que viaja

| Agente | Skills | Instruções globais | Subagentes |
|---|---|---|---|
| Claude Code | Sim | Sim | Sim |
| Codex | Sim | Sim | Não |
| Gemini CLI | Sim | Sim | Não |
| Conta claude.ai | Sim, com o prefixo do plugin | Não (ver passo 6) | Sim |

As skills viajam porque `SKILL.md` é um formato aberto, lido pelos três agentes, e `~/.agents/skills/` é um caminho comum que Codex e Gemini CLI consultam. Subagentes e plugins têm formato próprio em cada fornecedor, e por isso ficam só no Claude.

## Requisitos

- macOS ou Linux. Windows não é suportado: o sistema depende de symlinks.
- git, bash, python3 e rsync. O macOS traz os quatro depois de instaladas as ferramentas de linha de comando do Xcode.
- Uma conta no GitHub.
- Pelo menos um destes: Claude Code 2.1.273 ou mais recente, Codex, Gemini CLI. Os scripts só ligam os agentes cuja pasta existe.
- Para a parte do claude.ai, um plano do Claude com acesso a plugins em Customize.

Um aviso sobre o zsh, terminal padrão do macOS: ele não aceita linhas de comentário coladas (`# ...`) e responde `parse error`. Os blocos abaixo não têm comentários e podem ser colados inteiros.

## Início rápido

### 1. Crie o seu repositório a partir deste

Clique em **Use this template** no GitHub e crie um repositório novo. Deixe-o **privado**: ele vai guardar as suas instruções pessoais. Depois clone:

```bash
git clone git@github.com:SEU-USUARIO/SEU-REPO.git ~/rootstock
cd ~/rootstock
```

O nome da pasta é livre. Os scripts localizam o repositório a partir de onde estão.

### 2. Dê nome ao seu plugin

```bash
scripts/init.sh meu-plugin "Seu Nome"
```

O nome aceita minúsculas, números e hífens. Ele vira o prefixo das suas skills no claude.ai: com `ana`, a skill `revisar` aparece como `ana:revisar`. O script grava os manifestos dos três fornecedores: plugin e marketplace do Claude, plugin e marketplace do Codex, e extensão do Gemini CLI.

### 3. Traga as skills que você já tem

Copie cada skill existente para o repositório. O `-L` é necessário: skills instaladas com `npx skills` são symlinks, e sem ele você copiaria o atalho em vez do conteúdo.

```bash
rsync -aL --exclude .git ~/.claude/skills/minha-skill/ ~/rootstock/skills/minha-skill/
```

Não copie nem mexa em `~/.claude/skills/synced/`. Essa pasta pertence ao app do Claude.

Depois liste cada skill no `sources.json`, em `local`:

```json
{
  "upstream": {},
  "local": ["rootstock", "minha-skill"],
  "claude_only": [],
  "commits": {}
}
```

Não é preciso apagar os originais. O script de ligação move o que encontrar no destino para uma pasta de backup antes de criar o symlink.

### 4. Escreva o seu `AGENTS.md`

O `AGENTS.md` guarda as suas instruções globais. Cada agente o recebe com o nome que procura (`CLAUDE.md`, `AGENTS.md`, `GEMINI.md`), então escreva em termos que sirvam aos três e evite citar uma ferramenta que só um agente tem.

Abra o arquivo e troque o texto de exemplo entre os marcadores `profile:start` e `profile:end` por quem você é e como quer as respostas. Mantenha o arquivo curto. Ele entra em toda conversa, inclusive nas que não têm relação com o conteúdo, e cada linha a mais dilui as outras.

| Tipo de regra | Onde fica |
|---|---|
| Vale em qualquer conversa (idioma, tom, formato) | Bloco de perfil do `AGENTS.md` |
| Vale em qualquer trabalho de código | `AGENTS.md`, fora do bloco de perfil |
| Vale num assunto (design, escrita, uma ferramenta) | Uma skill |
| Vale num projeto | Arquivo de instruções na raiz do repositório do projeto |

### 5. Ligue o computador

Veja primeiro o que seria feito, depois aplique:

```bash
scripts/link.sh --dry-run
```

```bash
scripts/link.sh
```

O que o script faz:

- Cria um symlink por skill em `~/.claude/skills/` e outro em `~/.agents/skills/`. Liga item por item e nunca a pasta inteira, para preservar o que os apps guardam ali.
- Liga os seus agents em `~/.claude/agents/`.
- Aponta `~/.claude/CLAUDE.md`, `~/.codex/AGENTS.md` e `~/.gemini/GEMINI.md` para o `AGENTS.md` do repositório.
- Move o que já existia no destino para `<pasta do agente>/backups/link-<data>/`. Nada é apagado.
- Preserva um `AGENTS.md` ou `GEMINI.md` que já exista no Codex ou no Gemini e não seja link. Só avisa. Leve o conteúdo para o `AGENTS.md` do repositório, apague o arquivo antigo e rode o script de novo.
- Avisa quando a mesma skill está também em `~/.gemini/skills` ou `~/.codex/skills`, o que a faria aparecer duas vezes.
- Remove links que apontam para o repositório mas ficaram quebrados, o que acontece quando você apaga uma skill.

Rodar duas vezes dá o mesmo resultado. Rode de novo sempre que criar, renomear ou remover uma skill.

### 6. Chegue à sua conta claude.ai

O chat web, o app do celular e as sessões na nuvem não leem o seu disco. Para eles, o repositório funciona também como marketplace com um plugin, que o passo 2 já configurou. É essa sincronização que faz uma skill escrita no computador aparecer no celular.

Valide, faça o commit e envie:

```bash
claude plugin validate ~/rootstock
```

```bash
git add -A
git commit -m "Configuração inicial"
git push
```

No claude.ai, abra Customize > Plugins > Add > Add marketplace e informe `SEU-USUARIO/SEU-REPO`. Depois adicione o plugin da lista. Para repositório privado, o claude.ai pede para conectar o GitHub e dar ao Claude GitHub App acesso a esse repositório. Os limites são 200 MB e 5.000 arquivos por plugin.

Falta um ajuste no computador. A conta devolve o plugin para o Claude Code como `meu-plugin@synced`. Como as mesmas skills já chegam pelos symlinks, cada uma apareceria duas vezes (`/revisar` e `/meu-plugin:revisar`). Desative a cópia sincronizada, e não instale o plugin localmente com `/plugin install`:

```bash
claude plugin disable meu-plugin@synced
```

As instruções globais não chegam à conta. O chat tem um campo próprio para isso, as preferências do perfil em Settings, e ele só aceita texto colado. Este comando extrai o bloco de perfil do `AGENTS.md` e o copia para a área de transferência:

```bash
scripts/profile.sh
```

Cole em Settings, nas preferências do perfil. Este é o único destino sem sincronização, então repita o comando quando o bloco mudar. O texto continua sendo um só, guardado no `AGENTS.md`.

## Rotas de marketplace, fornecedor a fornecedor

Os detalhes por trás da tabela acima. O passo 6 do início rápido já configura a rota do Claude.

### Claude: a sincronização da conta

É a rota do passo 6, e a razão de ser deste projeto.

- Você adiciona o marketplace uma vez, em claude.ai > Customize > Plugins. Repositório privado funciona depois de conectar o GitHub e dar ao Claude GitHub App acesso a ele.
- Daí em diante a conta lê o repositório no GitHub. Um `git push` basta para atualizar as skills na web, no celular e nas sessões na nuvem.
- As skills chegam com o prefixo do plugin (`meu-plugin:skill`), e os subagentes de `agents/` vão junto.
- A conta devolve o plugin para o Claude Code do computador como `meu-plugin@synced`. É esse laço que você corta com `claude plugin disable meu-plugin@synced`, porque os symlinks já cobrem aquela máquina.
- Instruções globais não fazem parte de um plugin. Regras de um assunto ficam numa skill, que viaja. Regras universais vão para as preferências do perfil com `scripts/profile.sh`.

### OpenAI: Codex e o app desktop do ChatGPT

O Codex tem um sistema próprio de plugins, com marketplaces que apontam para um repositório git. Numa máquina sem os symlinks:

```bash
codex plugin marketplace add SEU-USUARIO/SEU-REPO
```

Depois instale o plugin pelo `/plugins` do Codex, ou pelo diretório de plugins do app desktop do ChatGPT, onde cada marketplace aparece como uma fonte. Para puxar mudanças posteriores:

```bash
codex plugin marketplace upgrade
```

**Até o momento, o plugin não chega ao celular.** Testado em novembro de 2026: este marketplace instala e funciona no Codex CLI e no app desktop do ChatGPT, e o plugin instalado ali não aparece no app do ChatGPT no celular. O marketplace do Codex é registrado na máquina, não na conta, então não há o que o celular buscar. O teste foi feito numa conta pessoal sem plano pago; se o resultado for outro em outro plano, abra uma issue.

O que continua em aberto:

- **Repositórios privados.** URLs git por SSH constam como fontes válidas, mas o tratamento de credenciais não é descrito.
- **ChatGPT na web.** Não testado. A rota documentada para a conta é publicar o plugin num workspace, o que exige um administrador.
- **Atualizações.** O manifesto tem um campo `version`. Se um upgrade não trouxer as suas mudanças, aumente-o em `.codex-plugin/plugin.json`.

Subagentes não entram: o Codex os define num formato `.toml` próprio.

### Google: Gemini CLI

O Gemini CLI instala extensões a partir de um repositório do GitHub que tenha um `gemini-extension.json` na raiz. Numa máquina sem os symlinks:

```bash
gemini extensions install https://github.com/SEU-USUARIO/SEU-REPO --auto-update
```

A extensão leva a pasta `skills/`, a pasta `agents/` (subagentes são um recurso em preview no Gemini CLI) e o `AGENTS.md` como arquivo de contexto, então as instruções também viajam. A instalação faz uma cópia; o `--auto-update` a mantém em dia, ou rode:

```bash
gemini extensions update --all
```

Pontos não confirmados:

- **Repositórios privados.** A documentação não diz. A instalação usa git, então as suas credenciais de git podem bastar.
- **O app do Gemini na web e no celular.** As extensões são documentadas só para o CLI. Não há rota deste repositório para o app do Gemini.

Para desenvolvimento local, `gemini extensions link <caminho>` faz com um link o que o `link.sh` faz item por item. Escolha um dos dois em cada máquina.

## Dia a dia

Toda edição acontece dentro do repositório, nunca nas pastas dos agentes. Peça ao agente para editar o arquivo no caminho do repositório: ferramentas de edição podem não escrever através de symlink.

| Você quer | O que fazer |
|---|---|
| Editar uma skill | Editar em `skills/<nome>/` |
| Criar uma skill | Criar a pasta, adicionar o nome em `sources.json` (`local`), rodar `scripts/link.sh` |
| Manter uma skill só no Claude | Adicionar o nome em `claude_only`, rodar `scripts/link.sh` |
| Mudar as instruções globais | Editar `AGENTS.md` |
| Mudar o perfil | Editar o bloco no `AGENTS.md`, rodar `scripts/profile.sh`, colar em Settings |
| Instalar uma skill de terceiros | Adicionar em `sources.json` (`upstream`), rodar `scripts/update-skills.sh` |
| Atualizar skills de terceiros | `scripts/update-skills.sh --check` para ver, sem a flag para baixar |
| Configurar outra máquina | `git clone` e depois `scripts/link.sh` |

Termine com commit e push. No computador a mudança vale na hora, porque o symlink aponta para o arquivo que você acabou de editar. Na conta, chega depois do push. O intervalo não está documentado; se uma alteração não aparecer, atualize o marketplace em Customize > Plugins.

## Skills de terceiros, com revisão

Uma skill de terceiros é registrada com o repositório do GitHub e o caminho da pasta dentro dele:

```json
"upstream": {
  "animate": { "repo": "emilkowalski/skills", "path": "skills/animate" }
}
```

O `scripts/update-skills.sh` baixa cada skill de `upstream`, sincroniza em `skills/` e registra o commit instalado. Ele não faz commit. Para antes, para que você revise o `git diff`: são repositórios de outras pessoas, alguns com scripts. Depois de adotar esse fluxo, não use mais `npx skills add` nem `npx skills update`. Eles recriam os symlinks antigos e tiram a skill do repositório.

### Fixar uma regra numa skill de terceiros

Quando duas skills cobrem o mesmo pedido, o agente escolhe pela descrição, e uma skill de terceiros com descrição ampla pode assumir pedidos que você queria tratados pelas suas. Acrescente `description_note` à entrada dela:

```json
"alguma-skill": {
  "repo": "dono/repositorio",
  "path": "alguma-skill",
  "description_note": "PRECEDENCE: use this skill only when the user names the product. For any other request of this kind, the user's own skills come first."
}
```

O script de atualização reinsere essa linha no fim da descrição da skill a cada atualização. Editar o `SKILL.md` à mão não duraria, porque a atualização seguinte sobrescreve o arquivo.

## `sources.json`

| Chave | O que guarda |
|---|---|
| `local` | Skills mantidas por você, editadas direto no repositório |
| `upstream` | Skills de terceiros, com o repositório de origem. O `update-skills.sh` as atualiza |
| `claude_only` | Skills que só fazem sentido no Claude. O `link.sh` não as liga ao Codex nem ao Gemini |
| `commits` | Preenchida pelo `update-skills.sh` com a versão instalada de cada origem |

## Skills que funcionam em qualquer agente

- Frontmatter com `name` e `description`. O `name` usa minúsculas, números e hífens e é igual ao nome da pasta.
- Descreva a ação, não a ferramenta: "edite o arquivo" em vez do nome de uma ferramenta de um agente.
- Caminhos relativos à pasta da skill. Um `~/.claude/skills/...` fixo no corpo quebra a skill no Codex e no Gemini. Se não der para corrigir, coloque a skill em `claude_only`.
- Um `SKILL.md` por pasta de skill.
- O que só vale para um agente vai para `references/<agente>.md` dentro da skill, lido sob demanda.

### Como cada ferramenta trata os nomes

| Ferramenta | Quando o nome da pasta e o `name` diferem |
|---|---|
| Padrão Agent Skills | Não permite: o `name` deve ser igual ao nome da pasta |
| Claude Code e plugins do Claude | Registra os dois nomes, e a skill aparece duas vezes |
| Codex | Identifica pelo `name`; duas skills com o mesmo `name` aparecem ambas |
| Gemini CLI | Identifica pelo `name`; a pasta de maior precedência vence e a outra cópia fica escondida |

O Claude acrescenta o prefixo `plugin:` ao listar skills de plugin. Ele nunca deve estar escrito no `name`. Um `SKILL.md` em subpasta de outra skill (`examples/`, `.claude/skills/`) é carregado por um plugin do Claude como skill separada.

## Como conferir que funcionou

Links quebrados (o comando não deve imprimir nada):

```bash
find ~/.claude/skills ~/.agents/skills -maxdepth 1 -type l ! -exec test -e {} \; -print
```

Quantidade de skills ligadas ao Codex e ao Gemini (o total do repositório menos as de `claude_only`):

```bash
ls ~/.agents/skills | wc -l
```

Arquivos de instruções (as três linhas devem terminar no `AGENTS.md` do seu repositório):

```bash
ls -l ~/.claude/CLAUDE.md ~/.codex/AGENTS.md ~/.gemini/GEMINI.md
```

Em cada agente, abra uma sessão nova e liste as skills: `/skills` no Claude Code e no Codex, `/skills list` no Gemini CLI. Cada skill deve aparecer uma vez.

## Notas de campo: o que dá errado

| Sintoma | Causa | Correção |
|---|---|---|
| `zsh: parse error near ')'` ao colar comandos | Uma linha de comentário foi colada junto | Colar só os comandos |
| Skill aparece duas vezes no Claude Code | O plugin sincronizado da conta está ativo | `claude plugin disable meu-plugin@synced` |
| Skill aparece duas vezes com nomes parecidos | `name` do `SKILL.md` diferente do nome da pasta | Igualar o `name` à pasta |
| Uma skill desconhecida apareceu na conta | `SKILL.md` em subpasta de outra skill | Remover a subpasta |
| Skill aparece duas vezes no Gemini ou no Codex | Existe também em `~/.gemini/skills` ou `~/.codex/skills` | Remover de lá; o `link.sh` diz quais são |
| Skill não aparece no celular | Plugin não adicionado à conta, ou push não feito | Conferir Customize > Plugins e `git status` |
| Plugin não aparece no app do ChatGPT no celular | O marketplace do Codex é registrado no computador, não na conta | Sem correção até o momento; ver a seção da OpenAI |
| O agente falha ao editar uma skill | Tentou escrever pelo symlink | Editar no caminho do repositório |
| `link.sh` diz que `AGENTS.md` ou `GEMINI.md` foi mantido | Já existia um arquivo real naquele agente | Levar o conteúdo para o `AGENTS.md` do repositório, apagar o antigo, rodar de novo |
| Repositório privado não é aceito no passo 6 | O GitHub App não tem acesso a ele | Autorizar nas configurações do Claude GitHub App |
| `git push` cai com `the remote end hung up unexpectedly` | Repositório grande para o buffer padrão | `git config http.postBuffer 524288000` e repetir |

## O que isto não cobre

- Subagentes não são portáveis. Os agents do repositório servem ao Claude (e ao Gemini CLI pela rota de extensão, como recurso em preview); o Codex usa arquivos `.toml` próprios.
- As instruções globais não chegam à conta claude.ai. Lá valem as preferências do perfil e as skills do plugin.
- Declarar o marketplace no `.claude/settings.json` de um projeto (`extraKnownMarketplaces`, `enabledPlugins`) não tem efeito em sessões na nuvem. Adicione pelo claude.ai, como no passo 6.
- Uma skill que depende de um programa instalado no computador, como uma CLI, carrega na conta mas não executa em sessões na nuvem.
- Servidores MCP não viajam com o plugin. Para tê-los em todo lugar, adicione como conectores do claude.ai e remova a cópia local.
- Settings, hooks e permissões ficam com cada agente.

## Estado

Este arranjo está em uso no macOS com o Claude Code e o marketplace do claude.ai, e os scripts foram testados no macOS e no Linux. O marketplace do Codex está confirmado no computador (Codex CLI e app desktop do ChatGPT) e não chega ao app do ChatGPT no celular. A extensão do Gemini CLI não foi testada. Os caminhos do Codex e do Gemini CLI seguem a documentação de cada ferramenta em novembro de 2026, e as duas já mudaram as pastas de skills mais de uma vez. Se as skills não aparecerem numa delas, confira a documentação atual antes de alterar os scripts, e abra uma issue.

## Estrutura

```
rootstock/
├── AGENTS.md                (instruções globais, fonte única)
├── sources.json             (origem de cada skill)
├── skills/
│   └── rootstock/           (ensina o seu agente a manter este sistema)
├── agents/                  (subagentes, só Claude)
├── scripts/
│   ├── init.sh              (dá nome ao plugin, grava os manifestos)
│   ├── link.sh              (liga o repositório aos agentes)
│   ├── profile.sh           (copia o bloco de perfil para o Settings do claude.ai)
│   └── update-skills.sh     (atualiza skills de terceiros)
├── .claude-plugin/          (marketplace e plugin do Claude)
├── .codex-plugin/           (plugin do Codex)
├── .agents/plugins/         (marketplace do Codex)
├── gemini-extension.json    (extensão do Gemini CLI)
└── assets/                  (cabeçalho do README; pode apagar na sua cópia)
```

A skill `rootstock` incluída documenta o sistema inteiro para o seu agente. Com ela, dá para pedir em linguagem comum: "adicione esta skill ao meu rootstock", "por que esta skill aparece duas vezes?", "atualize minhas skills de terceiros".

## Contribuições

Issues e pull requests são bem-vindos, sobretudo relatos de quem usa a rota de marketplace do Codex ou de extensão do Gemini: se repositórios privados funcionam, como as atualizações chegam e o que alcança os apps da web e do celular.

## Licença

MIT. Veja [LICENSE](LICENSE).
