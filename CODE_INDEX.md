# Índice de código — exeperimetes

> Índice inicial de navegação. Os caminhos abaixo foram conferidos na árvore da branch `main`. As descrições indicam a função sugerida pelos nomes e pela organização dos arquivos; não substituem a auditoria de cada script.

## Configuração e cenas

| Caminho | Uso / observação |
|---|---|
| `project.godot` | Configuração principal do projeto Godot, versão e Input Map. |
| `Main.gd` | Script de nível superior; confirmar suas responsabilidades durante a auditoria. |
| `node_2d.tscn` | Cena de grande porte presente na raiz. |
| `cenas/player.tscn` | Cena do personagem do jogador. |
| `inimigos/base.tscn` | Cena-base de inimigo. |
| `inimigos/raptor.tscn` | Cena do Raptor. |
| `inimigos/tytan.tscn` | Cena do Tytan. |
| `animation_editor.tscn` | Cena do editor de animação. |
| `WeaponEditor.tscn` | Cena do editor de configurações de jogo. |

## Scripts GDScript

### Personagem e lógica geral
- `scripts/Player.gd` — lógica do jogador.
- `scripts/basee.gd` — script auxiliar; responsabilidade a confirmar.
- `scripts/FloorScript.gd` — lógica associada ao chão/plataforma.
- `Main.gd` — lógica de nível superior.

### Sistemas de jogo e dados
- `scripts/Weapon.gd`
- `scripts/weapon_data.gd`
- `scripts/weapon_editor.gd`
- `WeaponEditor.gd`
- `scripts/WeaponPreview.gd`
- `scripts/MuzzleGizmo.gd`
- `scripts/arm_pose_data.gd`

> Existem implementações de editor em mais de um caminho. A relação entre elas ainda precisa ser verificada antes de consolidar ou remover qualquer arquivo.

### Interface
- `scripts/HUD.gd` — interface/HUD.

### Entidades e efeitos
- `scripts/raptor.gd`
- `scripts/inimigos/tytan.gd`
- `scripts/Bullet.gd`
- `scripts/FlameBullet.gd`
- `scripts/GrenadeBullet.gd`
- `scripts/WideBullet.gd`
- `scripts/SaberSlash.gd`
- `scripts/SaberWave.gd`
- `inimigos/raptor.gdshader` — shader associado ao Raptor.

## Dados e recursos

| Diretório | Conteúdo identificado |
|---|---|
| `Nova pasta/` | Arquivos de configuração JSON. O nome da pasta é provisório e deve ser revisado. |
| `sprites/player/` | Sprites e partes visuais do jogador. |
| `sprites/inimigos/` | Sprites dos inimigos. |
| `sprites/bullets/` | Recursos visuais de efeitos do jogo. |
| `sprites/weapons/` | Recursos visuais de equipamentos do jogo. |
| `sprites/tilesets/` | Recursos de tileset e ferramentas auxiliares. |
| `map/` | Recursos relacionados ao mapa. |
| `addons/godot-git-plugin/` | Plugin Git de terceiros incluído no projeto. |

## Termos úteis para localizar código

Use a busca do GitHub dentro deste repositório com termos como:

- `func _ready` — inicialização de nós.
- `func _process` e `func _physics_process` — atualizações por quadro e física.
- `@export` — propriedades expostas no Inspector.
- `signal` e `emit_signal` — comunicação por sinais.
- `preload(` e `load(` — carregamento de recursos.
- `res://` — caminhos internos do projeto.
- `instantiate(` — criação de instâncias de cenas/recursos.
- `get_node(` e `$ ` — acesso à árvore de nós.
- `Input.is_action` — leitura de ações do Input Map.

Exemplos de consultas no GitHub:

- `repo:nayokofarynight-arch/tiro2 language:GDScript`
- `repo:nayokofarynight-arch/tiro2 "func _physics_process"`
- `repo:nayokofarynight-arch/tiro2 "class_name"`
- `repo:nayokofarynight-arch/tiro2 "res://"`

## Observações da auditoria

- O projeto declara compatibilidade com Godot 4.2 e renderizador GL Compatibility em `project.godot`.
- A configuração atual não declara `run/main_scene`. A cena de inicialização correta precisa ser confirmada antes de orientar a execução pelo botão Play.
- Este índice é inicial e deve ser atualizado quando a estrutura e as responsabilidades dos scripts forem verificadas integralmente.
