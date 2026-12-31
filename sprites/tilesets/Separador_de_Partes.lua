-- Separador de Partes para Aseprite
-- Separacao assistida: selecione a regiao e copie-a para uma camada organizada.
-- O desenho original nao e apagado. Requer um sprite aberto.

local ROOTS = {
  "01_CABECA_E_ROSTO", "02_EXPRESSOES", "03_CABELO",
  "04_CORPO_E_POSES", "05_ROUPAS_E_ARMADURAS",
  "06_ACESSORIOS", "07_REFERENCIAS"
}

local CATEGORIES = {
  "Olho esquerdo", "Olho direito", "Olhos", "Pupilas/iris",
  "Sobrancelhas", "Boca", "Nariz", "Rosto/cabeca",
  "Franja", "Cabelo lateral", "Cabelo traseiro", "Cabelo completo",
  "Pescoço", "Tronco", "Braco esquerdo", "Braco direito",
  "Mao esquerda", "Mao direita", "Perna esquerda", "Perna direita",
  "Pes", "Roupa", "Armadura", "Acessorio", "Arma", "Outro"
}
local EXPRESSIONS = {
  "Neutra", "Feliz", "Triste", "Bravo", "Assustado",
  "Surpreso", "Confuso", "Serio", "Debochado", "Personalizada"
}
local POSES = {
  "Em pe", "Andando", "Correndo", "Pulando", "Sentado",
  "Atacando", "Defendendo", "Agachado", "Pose lateral", "Personalizada"
}

local function safeName(value)
  local s = tostring(value or ""):gsub("^%s+", ""):gsub("%s+$", "")
  return (s:gsub("[/\\:*?\"<>|]", "_"))
end

local function childByName(parent, name)
  if not parent.layers then return nil end
  for _, layer in ipairs(parent.layers) do
    if layer.name == name then return layer end
  end
  return nil
end

local function ensureGroup(sprite, parent, name)
  local found = childByName(parent, name)
  if found then return found end
  local group = sprite:newGroup()
  group.name = name
  group.parent = parent
  return group
end

local function ensureRoots(sprite)
  for _, name in ipairs(ROOTS) do ensureGroup(sprite, sprite, name) end
end

local function groupForCategory(sprite, category)
  local root = "07_REFERENCIAS"
  if category == "Olho esquerdo" or category == "Olho direito" or
     category == "Olhos" or category == "Pupilas/iris" or
     category == "Sobrancelhas" or category == "Boca" or
     category == "Nariz" or category == "Rosto/cabeca" then
    root = "01_CABECA_E_ROSTO"
  elseif category:find("Cabelo") or category == "Franja" then
    root = "03_CABELO"
  elseif category == "Pescoço" or category == "Tronco" or
     category:find("Braco") or category:find("Mao") or
     category:find("Perna") or category == "Pes" then
    root = "04_CORPO_E_POSES"
  elseif category == "Roupa" or category == "Armadura" then
    root = "05_ROUPAS_E_ARMADURAS"
  elseif category == "Acessorio" or category == "Arma" then
    root = "06_ACESSORIOS"
  end
  return ensureGroup(sprite, sprite, root)
end

local function copySelection(sprite, layerName, parentGroup)
  if not sprite.selection or sprite.selection.isEmpty then
    app.alert("Selecione uma parte do desenho antes de copiar para uma camada.")
    return false
  end
  app.command.NewLayer{name=layerName, viaCopy=true, top=true}
  local newLayer = app.layer
  if not newLayer then
    app.alert("Aseprite nao criou a camada. Verifique se a camada ativa e editavel.")
    return false
  end
  newLayer.name = layerName
  newLayer.parent = parentGroup
  app.refresh()
  return true
end

local function createVariant(sprite, rootName, variantName)
  local root = ensureGroup(sprite, sprite, rootName)
  local name = safeName(variantName)
  if name == "" then name = "Personalizada" end
  local group = ensureGroup(sprite, root, name)
  app.alert("Grupo pronto: " .. rootName .. " / " .. name ..
    "\nAgora separe as pecas com uma selecao e copie-as para camadas.")
  return group
end

local function main()
  local sprite = app.sprite
  if not sprite then
    app.alert("Abra um arquivo .ase ou .aseprite antes de executar o script.")
    return
  end

  local dlg = Dialog{title="Separador de Partes - Aseprite"}
  dlg:label{text="FLUXO ASSISTIDO"}
  dlg:label{text="1. Selecione uma parte no canvas. 2. Escolha a categoria. 3. Copie para uma camada."}
  dlg:separator{text="Separar uma parte"}
  dlg:combobox{id="category", label="Categoria", options=CATEGORIES, option="Olho esquerdo"}
  dlg:entry{id="partname", label="Nome da camada", text="Olho_01"}
  dlg:check{id="keepOriginal", label="Preservar desenho original (recomendado)", selected=true}
  dlg:button{id="copyPart", text="Copiar selecao para camada"}
  dlg:separator{text="Preparar organizacao"}
  dlg:button{id="structure", text="Criar grupos-base"}
  dlg:separator{text="Variacoes reutilizaveis"}
  dlg:combobox{id="expression", label="Expressao", options=EXPRESSIONS, option="Neutra"}
  dlg:button{id="makeExpression", text="Criar grupo da expressao"}
  dlg:combobox{id="pose", label="Pose", options=POSES, option="Em pe"}
  dlg:button{id="makePose", text="Criar grupo da pose"}
  dlg:separator{text="Dica: crie uma camada para cada olho, boca, franja, membro ou acessorio."}
  dlg:button{id="close", text="Fechar", focus=true}
  dlg:show{wait=true}

  local data = dlg.data
  if not data then return end

  if data.structure then
    ensureRoots(sprite)
    app.alert("Estrutura criada. Os grupos-base estao na timeline.")
  elseif data.copyPart then
    ensureRoots(sprite)
    local category = data.category or CATEGORIES[1]
    local layerName = safeName(data.partname)
    if layerName == "" then layerName = safeName(category) end
    local parent = groupForCategory(sprite, category)
    if copySelection(sprite, layerName, parent) then
      app.alert("Parte copiada para a camada: " .. layerName ..
        "\nA camada original foi preservada.")
    end
  elseif data.makeExpression then
    createVariant(sprite, "02_EXPRESSOES", data.expression or "Personalizada")
  elseif data.makePose then
    createVariant(sprite, "04_CORPO_E_POSES", data.pose or "Personalizada")
  end
end

main()
