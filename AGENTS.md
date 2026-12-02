# inPaaS Development Kit

Este repositório privado contém o runtime, a extensão VS Code, scripts e
templates compartilhados pelos projetos inPaaS. Alterações nele são restritas
aos mantenedores do kit.

## Base de conhecimento compartilhada

Os contratos, padrões e procedimentos usados pela IA ficam no repositório
separado `inpaas-ai-knowledge`. Antes de atuar em um projeto que use este kit,
leia integralmente o `AGENTS.md` desse repositório e os documentos aplicáveis
em `docs/`.

Mantenha os dois repositórios como pastas irmãs. A partir da raiz do kit, a
base está em:

`..\inpaas-ai-knowledge\AGENTS.md`

Se essa estrutura não puder ser usada, defina o caminho da base no `AGENTS.md`
do projeto. Use
`scripts/update-ai-knowledge.ps1` para clonar ou atualizar a cópia irmã sem
sobrescrever alterações locais. Em seguida, use
`scripts/install-ai-skills.ps1` para ligar as skills da base (`skills/`) em
`~/.claude/skills` e `~/.codex/skills` (no Windows PowerShell 5, executar com
`powershell -ExecutionPolicy Bypass -File scripts\install-ai-skills.ps1`).

## Base de conhecimento privada opcional

Após ler a base compartilhada, se existir, leia também a base privada local do
usuário:

`..\inpaas-private-knowledge\AGENTS.md`

Essa pasta é privada e não deve ser adicionada ao workspace compartilhado nem
ter seu conteúdo copiado para o kit ou para a base compartilhada.

## Limites de atuação

- **Criação somente sob pedido.** Nunca criar implicitamente um source, form,
  entidade, label, módulo, pattern ou outro cadastro. Quando o usuário pedir a
  criação, usar os contratos documentados na base (`platform.md`, "Contrato
  operacional para criar resources pelo agente", e as skills) — sempre pela API
  do Studio através do servidor local, nunca por SQL. Se um recurso novo for
  necessário e não tiver sido pedido, propor o conteúdo e perguntar antes.
- **Módulo.** Todo recurso criado usa o módulo ativo selecionado no plugin para
  o projeto e ambiente (lido do estado do VS Code por
  `inpaas-ai-knowledge/skills/shared/active-module.js`). A única exceção é o
  usuário indicar explicitamente o módulo de outro recurso. Nunca inferir o
  módulo pela chave, pelo form base ou pelo assunto; sem seleção válida, parar e
  pedir que o módulo seja selecionado no plugin.
- **Confirmação.** Entities alteram o banco: antes de publicar, apresentar a
  estrutura completa (nova) ou o diff (existente), destacar alterações
  destrutivas e aguardar confirmação explícita daquele conteúdo. Sources e forms
  podem ser criados (quando pedidos), alterados e publicados sem confirmação,
  validando antes de gravar, pois salvar em `source/` ou `forms/` já publica.
- **Recursos existentes.** São baixados por sua chave; um arquivo local pode ter
  trabalho não publicado — não sobrescrevê-lo com um novo download sem pedido.
- **Produto.** Forms e patterns do produto com suporte a strategy são somente
  leitura; customizar pelos recursos de extensão (skill
  `inpaas-form-strategy`).
- Não modificar fontes da plataforma Java usados como referência sem
  solicitação explícita.
- Preservar alterações existentes e evitar operações destrutivas.

## Estrutura deste repositório

- `runtime/`: servidor local, proxy e inicialização compartilhados.
- `vscode-extension/`: código-fonte único da extensão inPaaS Studio Tools.
- `scripts/`: instalação e utilitários compartilhados.
- `templates/`: arquivos iniciais para novos projetos.
- `references/`: cópias de referência da plataforma; não as editar sem pedido
  explícito.

Regras reutilizáveis da plataforma pertencem à base de conhecimento, não a
este repositório. Decisões exclusivas de negócio permanecem no projeto que as
originou.
