# exeperimetes

Projeto independente de jogo em desenvolvimento, mantido neste repositório Godot.

> O nome comercial informado para o projeto é **exeperimetes**. O identificador interno atualmente gravado em `project.godot` é `tiro`.

## Estado do projeto

O repositório contém cenas, scripts GDScript, recursos visuais, configurações JSON e um plugin Git para Godot. A arquitetura e as dependências entre os sistemas ainda estão em fase de documentação e auditoria.

## Base técnica identificada

- **Engine:** Godot 4.2 (conforme `config/features` em `project.godot`).
- **Renderizador:** GL Compatibility.
- **Viewport configurado:** 1280 × 720.
- **Linguagem principal:** GDScript.
- **Estrutura:** projeto 2D baseado em cenas e nós Godot.

## Estrutura do repositório

| Caminho | Conteúdo |
|---|---|
| `project.godot` | Configurações do projeto e Input Map. |
| `Main.gd` | Script de nível superior. |
| `node_2d.tscn` | Cena localizada na raiz do projeto. |
| `cenas/` | Cenas do personagem e outras cenas do jogo. |
| `scripts/` | Scripts GDScript dos sistemas do jogo. |
| `scripts/inimigos/` | Scripts de lógica de inimigos. |
| `inimigos/` | Cenas e recursos visuais/shaders de inimigos. |
| `sprites/` | Recursos gráficos organizados por categoria. |
| `map/` | Recursos relacionados ao mapa. |
| `Nova pasta/` | Arquivos de dados JSON; nome provisório a revisar. |
| `addons/godot-git-plugin/` | Plugin de integração Git para Godot. |

Para localizar scripts específicos, consulte o [Índice de código](CODE_INDEX.md).

## Abrir o projeto

1. Instale uma versão compatível do Godot 4.2.
2. Clone ou baixe este repositório.
3. Abra o Godot e importe o projeto selecionando o arquivo `project.godot`.
4. Aguarde a importação dos recursos.

### Observação sobre a inicialização

Na versão atual de `project.godot` consultada para este README, não há uma configuração `run/main_scene`. Portanto, a cena principal de inicialização ainda precisa ser identificada e configurada após a validação das cenas existentes. Não foi presumido que uma cena específica seja a entrada correta.

## Controles configurados

O Input Map atual contém:

| Ação | Tecla |
|---|---|
| Movimento para esquerda | A |
| Movimento para direita | D |
| Movimento para cima | W |
| Movimento para baixo | S |
| Pulo | Espaço |

Outras ações podem ser consultadas em **Project > Project Settings > Input Map**.

## Documentação do projeto

- [Índice de código](CODE_INDEX.md) — mapa inicial dos scripts, cenas, recursos e termos de busca.
- `project.godot` — configuração técnica efetiva do projeto.

## Notas importantes

- Este README descreve apenas o que foi possível confirmar na estrutura e nas configurações atuais do repositório.
- Os nomes e as responsabilidades de alguns scripts ainda precisam ser confirmados por leitura e auditoria.
- Nenhum arquivo de jogo foi alterado como parte da criação desta documentação.
- O índice de busca interno do GitHub é administrado pela própria plataforma. O arquivo `CODE_INDEX.md` é um mapa de navegação para pessoas e ferramentas; ele não substitui nem força a criação do índice nativo do GitHub.
