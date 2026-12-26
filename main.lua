
-- name: Skinwalker: Esse Sou Eu?
-- id: skinwalker_esse_sou_eu
-- version: 5.3.0
-- permissions: commands

local diaInicio = -1
local diaAtual = -1
local eventoDiaFeito = {}
local cachorroDomesticado = false
local historiaIniciada = false
local casaVista = false
local nomeCachorro = "Bob"

local timerSemDomar = 0
local avisoDomarEnviado = false
local timerSemNome = 0
local ossosAntes = 15
local ultimoAvisoBater = -100

local perseguindo = false
local missaoSalvar = false
local cachorroLevantado = false
local portalCriado = false
local finalConcluido = false
local morreuNoDia6 = false
local mundoCorrompido = false

local ticks = 0
local timerPerseguicao = 0
local timerFuga2Min = 0
local delayDia6 = 0
local delayPorta = 0
local portalPos = nil
local casaPos = nil

local function msgJSON(cor, texto, italico, negrito)
    local b = negrito and "true" or "false"
    local i = italico and "true" or "false"
    commands.run(string.format('tellraw @a {"text":%q,"color":%q,"bold":%s,"italic":%s}', texto, cor or "white", b, i))
end

local function msgPlayer(cor, prefixo, sufixo, negrito)
    local b = negrito and "true" or "false"
    commands.run(string.format('tellraw @a [{"text":%q,"color":%q,"bold":%s},{"selector":"@p","color":%q,"bold":%s},{"text":%q,"color":%q,"bold":%s}]', prefixo, cor, b, cor, b, sufixo, cor, b))
end

local function tocarSom(som, vol, pitch)
    commands.run(string.format("playsound %s master @a ~ ~ ~ %.1f %.1f", som, vol or 1.0, pitch or 0.6))
end

local function getPlayerPos()
    local p = player.get and player.get()
    local px = (p and p.x) or (player.x and player.x()) or 0
    local py = (p and p.y) or (player.y and player.y()) or 64
    local pz = (p and p.z) or (player.z and player.z()) or 0
    local nome = (p and p.name) or (player.name and player.name()) or "Voce"
    return px, py, pz, nome
end

local function construirCasaFamiliarRelativa()
    commands.run("execute at @p run fill ~8 ~ ~-4 ~17 ~5 ~4 minecraft:air")
    commands.run("execute at @p run fill ~8 ~-8 ~-3 ~16 ~-1 ~3 minecraft:cobblestone")
    commands.run("execute at @p run fill ~10 ~ ~-3 ~16 ~4 ~3 minecraft:oak_planks")
    commands.run("execute at @p run fill ~11 ~ ~-2 ~15 ~3 ~2 minecraft:air")
    commands.run("execute at @p run setblock ~10 ~ ~0 minecraft:oak_door[facing=east,half=lower]")
    commands.run("execute at @p run setblock ~10 ~1 ~0 minecraft:oak_door[facing=east,half=upper]")
    commands.run("execute at @p run fill ~12 ~1 ~-3 ~14 ~2 ~-3 minecraft:glass")
    commands.run("execute at @p run fill ~12 ~1 ~3 ~14 ~2 ~3 minecraft:glass")
    commands.run("execute at @p run setblock ~14 ~ ~2 minecraft:red_bed[facing=east,part=foot]")
    commands.run("execute at @p run setblock ~15 ~ ~2 minecraft:red_bed[facing=east,part=head]")
    commands.run("execute at @p run setblock ~14 ~ ~-2 minecraft:chest")
    commands.run("execute at @p run setblock ~15 ~ ~-2 minecraft:chest")
    commands.run("execute at @p run setblock ~13 ~ ~-2 minecraft:crafting_table")
    commands.run("execute at @p run setblock ~12 ~ ~-2 minecraft:furnace")
    commands.run("execute at @p run setblock ~11 ~2 ~-1 minecraft:torch")
    commands.run("execute at @p run setblock ~15 ~2 ~1 minecraft:torch")
end
local function marcarComoDomesticado()
    if cachorroDomesticado then return end
    cachorroDomesticado = true
    timerSemNome = 1

    commands.run("effect clear @p minecraft:slowness")
    commands.run("effect clear @p minecraft:jump_boost")
    commands.run("execute at @e[tag=sw_dog,limit=1] run particle minecraft:heart ~ ~1 ~ 0.3 0.3 0.3 0 10")
    commands.run("data merge entity @e[tag=sw_dog,limit=1] {NoAI:0b,Sitting:0b,Invulnerable:1b}")
    msgJSON("yellow", "para a historia comecar defina o nome dele com o comando /nome (seu nome aqui)", false, true)
    tocarSom("minecraft:entity.experience_orb.pickup", 1.0, 1.0)
end

local function iniciarContagemDias(nomeEscolhido)
    if historiaIniciada then return end
    historiaIniciada = true
    cachorroDomesticado = true
    nomeCachorro = nomeEscolhido
    diaInicio = world.day()

    commands.run("effect clear @p minecraft:slowness")
    commands.run("effect clear @p minecraft:jump_boost")
    commands.run(string.format('data merge entity @e[tag=sw_dog,limit=1] {NoAI:0b,Sitting:0b,Invulnerable:1b,CustomName:"\\"%s\\"",CustomNameVisible:1b}', nomeCachorro))
    msgJSON("green", "Nome definido! Seu cachorro agora se chama " .. nomeCachorro .. ". A historia comecou (Dia 1)!", false, true)
    tocarSom("minecraft:entity.wolf.ambient", 1.0, 1.2)
end

local function comecarHistoria()
    if eventoDiaFeito[0] then return end
    eventoDiaFeito[0] = true

    local px, py, pz = getPlayerPos()
    casaPos = {x = math.floor(px) + 9, y = math.floor(py), z = math.floor(pz)}

    construirCasaFamiliarRelativa()
    commands.run('execute at @p run summon minecraft:wolf ~9 ~ ~0 {PersistenceRequired:1b,Invulnerable:1b,Tags:["sw_dog"]}')
    commands.run("give @p minecraft:bone 15")

    msgJSON("gray", "Voce caiu em um universo paralelo... Mas algo esta errado: voce JA existe aqui.", true, false)
    msgJSON("yellow", "Ha uma cabana logo perto com um cachorro esperando na porta...", false, false)
    tocarSom("minecraft:entity.enderman.teleport", 1.0, 0.5)
end

local function spawnarCopia(xOffset, yOffset, zOffset, tag, olhandoParado)
    local _, _, _, nome = getPlayerPos()
    local aiTag = olhandoParado and "NoAI:1b," or ""
    local cmd = string.format(
        'execute at @p run summon minecraft:zombie ^%.1f ^%.1f ^%.1f {CustomName:"\\"%s\\"",CustomNameVisible:1b,%sSilent:1b,IsBaby:0b,Invulnerable:1b,PersistenceRequired:1b,CanPickUpLoot:0b,Tags:["%s","sw_entity"],ArmorItems:[{id:"minecraft:leather_boots",Count:1b,tag:{display:{color:0}}},{id:"minecraft:leather_leggings",Count:1b,tag:{display:{color:0}}},{id:"minecraft:leather_chestplate",Count:1b,tag:{display:{color:0}}},{id:"minecraft:player_head",Count:1b,tag:{SkullOwner:"%s"}}]}',
        xOffset, yOffset, zOffset, nome, aiTag, tag, nome
    )
    commands.run(cmd)
end

local function responderChatCachorro(texto)
    local msg = string.lower(texto)

    if string.find(msg, "quem") and (string.find(msg, "ele") or string.find(msg, "outro") or string.find(msg, "monstro")) then
        msgPlayer("red", "[" .. nomeCachorro .. "]: Ele tem o rosto e o nome de ", "... mas nao tem alma. Ele pertence a este mundo.", false)
    elseif string.find(msg, "quem") and (string.find(msg, "voce") or string.find(msg, "você") or string.find(msg, string.lower(nomeCachorro))) then
        msgPlayer("red", "[" .. nomeCachorro .. "]: Eu sou o cachorro que o outro ", " abandonou. Quando senti seu cheiro, achei que voce tinha voltado.", false)
    elseif string.find(msg, "casa") or string.find(msg, "familiar") then
        msgJSON("red", "[" .. nomeCachorro .. "]: Era aqui que voce morava neste universo... antes de ele mudar.", false, false)
    elseif string.find(msg, "fugir") or string.find(msg, "sair") or string.find(msg, "onde") or string.find(msg, "fazer") then
        msgJSON("red", "[" .. nomeCachorro .. "]: Nao olhe para tras quando a noite cair. Se ele te achar, nao tente lutar, apenas corra.", false, false)
    elseif string.find(msg, "medo") or string.find(msg, "ajuda") or string.find(msg, "socorro") then
        msgJSON("red", "[" .. nomeCachorro .. "]: Eu vou ficar aqui para atrasar ele se precisar. So nao deixe ele te pegar.", false, false)
    else
        local respostas = {
            "Ele esta cada vez mais perto... voce precisa sair deste universo.",
            "Nao confie no que voce vir do lado de fora da janela.",
            "Ele imita tudo o que voce faz... mas os olhos dele nao mentem.",
            "Fique longe das portas quando escurecer."
        }
        msgJSON("red", "[" .. nomeCachorro .. "]: " .. respostas[math.random(1, #respostas)], false, false)
    end
    tocarSom("minecraft:entity.wolf.whine", 0.8, 0.7)
end

local function avisarNaoPodeMatar()
    commands.run("data merge entity @e[tag=sw_dog,limit=1] {Invulnerable:1b,Health:20f}")
    if (ticks - ultimoAvisoBater) >= 40 then
        ultimoAvisoBater = ticks
        msgJSON("red", "voce nao pode matar seu companheiro", false, true)
        tocarSom("minecraft:entity.wolf.whine", 1.0, 0.8)
    end
end

pcall(function()
    if commands and commands.register then
        commands.register("nome", function(args)
            if mundoCorrompido then return end
            local novoNome = type(args) == "table" and table.concat(args, " ") or tostring(args or "")
            if novoNome ~= "" then
                iniciarContagemDias(novoNome)
            else
                msgJSON("yellow", "Use: /nome (seu nome aqui)", false, false)
            end
        end)

        commands.register("falar", function(args)
            if mundoCorrompido then return end
            local fala = type(args) == "table" and table.concat(args, " ") or tostring(args or "")
            local dia = (diaInicio >= 0) and ((world.day() - diaInicio) + 1) or 1
            if historiaIniciada and dia >= 4 and not finalConcluido and not morreuNoDia6 then
                responderChatCachorro(fala)
            else
                msgJSON("gray", "(" .. nomeCachorro .. " apenas inclina a cabeca e late baixinho...)", true, false)
            end
        end)
    end
end)

pcall(function()
    events.on("entity_hurt", function(e)
        if e and e.entity and e.entity.type == "minecraft:wolf" then
            if e.cancel then e.cancel() end
            avisarNaoPodeMatar()
        end
    end)
    events.on("player_attack", function(e)
        if e and e.entity and e.entity.type == "minecraft:wolf" then
            if e.cancel then e.cancel() end
            avisarNaoPodeMatar()
        end
    end)
end)
local historiaPausada = false

local function estaNoCriativo()
    local p = player.get and player.get()
    local gm = (p and (p.gamemode or p.gameMode)) or (player.gamemode and player.gamemode()) or (player.gameMode and player.gameMode())
    if gm == 1 or string.lower(tostring(gm or "")) == "creative" then
        return true
    end
    if (p and p.isCreative) or (player.isCreative and player.isCreative()) then
        return true
    end
    return false
end

local function contarOssosNaMao()
    local p = player.get and player.get()
    local item = (p and (p.heldItem or p.mainHandItem)) or (player.heldItem and player.heldItem())
    if item and item.id and string.find(tostring(item.id), "bone") then
        return item.count or 15
    end
    return nil
end

local function renomearMundoTerror()
    pcall(function()
        if world.setName then world.setName("nao tem como escapar") end
        if world.rename then world.rename("nao tem como escapar") end
        if game and game.setWorldName then game.setWorldName("nao tem como escapar") end
    end)
    commands.run('title @p title {"text":"nao tem como escapar","color":"dark_red","bold":true}')
    commands.run('title @p subtitle {"text":"Dia 3","color":"gray","italic":true}')
end

events.on("tick", function()
    if not world.exists() or not player.exists() then return end

    if estaNoCriativo() then
        if not historiaPausada then
            historiaPausada = true
            msgJSON("yellow", "historia pausada player no criativo volte ao sobrevivencia para continuar", false, true)
            tocarSom("minecraft:block.note_block.bass", 1.0, 0.5)
        end
        if ticks % 20 == 0 then
            commands.run('title @p actionbar {"text":"HISTÓRIA PAUSADA (Volte ao Sobrevivência)","color":"yellow","bold":true}')
        end
        return
    elseif historiaPausada then
        historiaPausada = false
        msgJSON("green", "Sobrevivencia detectado! A historia voltou de onde parou...", false, true)
        tocarSom("minecraft:entity.experience_orb.pickup", 1.0, 1.0)
    end

    ticks = ticks + 1

    if not eventoDiaFeito[0] and ticks >= 40 then
        comecarHistoria()
    end

    if eventoDiaFeito[0] and not finalConcluido and not morreuNoDia6 and ticks % 10 == 0 then
        commands.run("data merge entity @e[tag=sw_dog,limit=1] {Invulnerable:1b,Health:20f}")
    end

    if eventoDiaFeito[0] and not cachorroDomesticado then
        timerSemDomar = timerSemDomar + 1

        if ticks % 4 == 0 then
            local qtdOssos = contarOssosNaMao()
            if qtdOssos and ossosAntes > qtdOssos then
                ossosAntes = qtdOssos
                commands.run("execute as @p run data modify entity @e[tag=sw_dog,limit=1] Owner set from entity @s UUID")
                marcarComoDomesticado()
            end
        end

        if not cachorroDomesticado and ticks % 10 == 0 then
            pcall(function()
                local entidades = world.entities(10)
                if entidades then
                    for _, ent in ipairs(entidades) do
                        if ent.type == "minecraft:wolf" and (ent.isTamed or ent.tamed or ent.sitting or ent.isSitting or ent.owner) then
                            marcarComoDomesticado()
                            break
                        end
                    end
                end
            end)
        end

        if not cachorroDomesticado and timerSemDomar >= 1200 then
            if not avisoDomarEnviado then
                avisoDomarEnviado = true
                commands.run("execute at @p run tp @e[tag=sw_dog,limit=1] ~ ~ ~ facing entity @p eyes")
                commands.run("data merge entity @e[tag=sw_dog,limit=1] {NoAI:1b,Sitting:0b,Invulnerable:1b}")
                msgJSON("red", "domestique ele para o mod funcionar", false, true)
                tocarSom("minecraft:entity.wolf.whine", 1.0, 0.8)
            end
            if ticks % 10 == 0 then
                commands.run("effect give @p minecraft:slowness 2 255 true")
                commands.run("effect give @p minecraft:jump_boost 2 128 true")
                commands.run("execute as @e[tag=sw_dog,limit=1] at @s run tp @s ~ ~ ~ facing entity @p eyes")
            end
        end
    end

    if cachorroDomesticado and not historiaIniciada then
        timerSemNome = timerSemNome + 1
        if timerSemNome >= 400 then
            iniciarContagemDias("Bob")
        end
    end

    if eventoDiaFeito[0] and not casaVista and casaPos and ticks % 10 == 0 then
        local px, py, pz = getPlayerPos()
        local dx = px - casaPos.x
        local dz = pz - casaPos.z
        local distCasa = math.sqrt(dx * dx + dz * dz)
        if not (distCasa > 8.5) then
            casaVista = true
            msgPlayer("white", "<", "> essa casa parece familiar", false)
            tocarSom("minecraft:ambient.cave", 0.8, 0.7)
        end
    end

    local hora = world.timeOfDay()
    local dia = (diaInicio >= 0) and ((world.day() - diaInicio) + 1) or 0

    if historiaIniciada and not mundoCorrompido and dia > diaAtual then
        diaAtual = dia

        if dia == 2 then
            msgJSON("gray", "[Dia 2] " .. nomeCachorro .. " nao para de encarar voce... nem quando anda.", true, false)
        elseif dia == 3 then
            renomearMundoTerror()
            msgJSON("white", "[Dia 3] Ele parou de te seguir e ficou encarando o nada...", true, false)
            tocarSom("minecraft:entity.wolf.whine", 1.0, 0.5)
        elseif dia == 4 then
            msgJSON("red", "[" .. nomeCachorro .. "]: saia enquanto pode", false, false)
            msgJSON("gray", "(Dica: use /falar (frase) no chat para conversar com " .. nomeCachorro .. ")", true, false)
            tocarSom("minecraft:ambient.cave", 1.0, 0.5)
        elseif dia == 6 and not morreuNoDia6 then
            msgJSON("red", "[" .. nomeCachorro .. "]: agora voce nao esta so observando", false, false)
            tocarSom("minecraft:entity.wolf.growl", 1.0, 0.5)
            delayDia6 = 1
        elseif dia >= 7 and not morreuNoDia6 and not eventoDiaFeito[7] then
            eventoDiaFeito[7] = true
            missaoSalvar = true
            msgJSON("yellow", "salve seu cachorro", false, true)
            tocarSom("minecraft:entity.wolf.howl", 1.0, 0.7)

            local px, py, pz = getPlayerPos()
            local rx, ry, rz = math.floor(px) + 16, math.floor(py), math.floor(pz)
            commands.run(string.format("fill %d %d %d %d %d %d minecraft:air", rx - 1, ry, rz - 1, rx + 1, ry + 2, rz + 1))
            commands.run(string.format("fill %d %d %d %d %d %d minecraft:cobblestone", rx - 1, ry - 4, rz - 1, rx + 1, ry - 1, rz + 1))
            commands.run(string.format('execute unless entity @e[tag=sw_dog] run summon minecraft:wolf %d %d %d {CustomName:"\\"%s\\"",CustomNameVisible:1b,PersistenceRequired:1b,Invulnerable:1b,Sitting:1b,NoAI:1b,Tags:["sw_dog"]}', rx, ry, rz, nomeCachorro))
            commands.run(string.format("tp @e[tag=sw_dog,limit=1] %d %d %d", rx, ry, rz))
            commands.run("execute as @p run data modify entity @e[tag=sw_dog,limit=1] Owner set from entity @s UUID")
            commands.run("effect give @e[tag=sw_dog] minecraft:glowing 30 0 true")
            spawnarCopia(22, 0, 22, "sw_observer", true)
        end
    end

    if historiaIniciada and not mundoCorrompido and dia == 2 and ticks % 5 == 0 then
        commands.run("execute as @e[tag=sw_dog] at @s run tp @s ~ ~ ~ facing entity @p eyes")
    end

    if historiaIniciada and not mundoCorrompido and dia == 3 and ticks % 4 == 0 then
        commands.run("data merge entity @e[tag=sw_dog,limit=1] {NoAI:1b,Sitting:0b}")
    end

    if historiaIniciada and not mundoCorrompido and dia >= 4 and not cachorroLevantado and not morreuNoDia6 and not finalConcluido and ticks % 10 == 0 then
        commands.run("data merge entity @e[tag=sw_dog,limit=1] {Sitting:1b,NoAI:1b}")
    end

    if historiaIniciada and not mundoCorrompido and dia == 5 and hora >= 12500 then
        if not eventoDiaFeito["noite5"] then
            eventoDiaFeito["noite5"] = true
            msgJSON("dark_red", "voce nao pode dormir voce esta por perto", false, true)
            tocarSom("minecraft:ambient.cave", 1.0, 0.5)
        end

        if not eventoDiaFeito["porta5"] and ticks % 10 == 0 then
            local px, py, pz = getPlayerPos()
            px, py, pz = math.floor(px), math.floor(py), math.floor(pz)
            for dx = -2, 2 do
                for dz = -2, 2 do
                    local b = world.block(px + dx, py, pz + dz)
                    if b and string.find(b, "_door") then
                        eventoDiaFeito["porta5"] = true
                        spawnarCopia(0, 0, 3.0, "sw_hallucination", true)
                        commands.run("execute as @e[tag=sw_hallucination] at @s run tp @s ~ ~ ~ facing entity @p eyes")
                        tocarSom("minecraft:entity.enderman.stare", 1.0, 0.5)
                        delayPorta = 1
                        break
                    end
                end
            end
        end
    end

    if delayPorta > 0 then
        delayPorta = delayPorta + 1
        if delayPorta >= 30 then
            delayPorta = 0
            commands.run("execute at @e[tag=sw_hallucination] run particle minecraft:large_smoke ~ ~1 ~ 0.3 0.5 0.3 0.05 25")
            commands.run("kill @e[tag=sw_hallucination]")
            tocarSom("minecraft:entity.enderman.teleport", 1.0, 0.6)
        end
    end

    if mundoCorrompido then
        if ticks % 15 == 0 then
            commands.run('title @p actionbar {"text":"ERRO: UNIVERSO CORROMPIDO","color":"dark_red","bold":true}')
            commands.run("execute at @p run particle minecraft:portal ~ ~1 ~ 2 2 2 0.1 20")
        end
        return
    end

    if delayDia6 > 0 then
        delayDia6 = delayDia6 + 1
        if delayDia6 == 160 then
            msgJSON("dark_red", "olhe para traz de voce", false, true)
            tocarSom("minecraft:ambient.cave", 1.0, 0.4)
        elseif delayDia6 >= 210 then
            delayDia6 = 0
            spawnarCopia(0, 0, -4.5, "sw_stalker", false)
            commands.run("effect give @p minecraft:darkness 5 0 true")
            tocarSom("minecraft:entity.warden.sonic_boom", 1.0, 0.5)
            tocarSom("minecraft:entity.enderman.scream", 1.0, 0.5)
            msgPlayer("dark_red", "[", "]: nao se esconda so corra", true)
            msgJSON("yellow", "Sobreviva por 30 segundos!", false, true)
            perseguindo = true
            timerPerseguicao = 0
        end
    end

    if perseguindo then
        timerPerseguicao = timerPerseguicao + 1
        local segRestantes = math.max(0, 30 - math.floor(timerPerseguicao / 20))

        if ticks % 10 == 0 then
            commands.run(string.format('title @p actionbar {"text":"CORRA! Sobreviva por: %ds","color":"red","bold":true}', segRestantes))
        end

        if ticks % 40 == 0 then
            tocarSom("minecraft:entity.warden.heartbeat", 1.0, 0.8)
            commands.run("execute at @e[tag=sw_stalker] run effect give @p[distance=..6] minecraft:darkness 3 0 true")
        end

        if ticks % 2 == 0 then
            commands.run("execute as @e[tag=sw_stalker] at @s run tp @s ^ ^ ^0.56 facing entity @p feet")
            commands.run("execute at @e[tag=sw_stalker] run particle minecraft:squid_ink ~ ~1.65 ~ 0.14 0.10 0.14 0 10")
            commands.run("execute at @e[tag=sw_stalker] run particle minecraft:large_smoke ~ ~0.9 ~ 0.25 0.5 0.25 0.01 4")
            commands.run("execute at @e[tag=sw_stalker] run fill ~-1 ~ ~-1 ~1 ~2 ~1 air destroy")
            commands.run("execute at @e[tag=sw_stalker] run effect give @p[distance=..1.6] minecraft:instant_damage 1 0 true")
        end

        if timerPerseguicao >= 600 then
            perseguindo = false
            commands.run("execute at @e[tag=sw_stalker] run particle minecraft:large_smoke ~ ~1 ~ 0.5 1.0 0.5 0.05 45")
            commands.run("kill @e[tag=sw_stalker]")
            tocarSom("minecraft:entity.enderman.teleport", 1.0, 0.5)
            commands.run('title @p actionbar {"text":"VOCÊ SOBREVIVEU!","color":"green","bold":true}')
            msgJSON("gray", "Os 30 segundos passaram e ele desapareceu... Durma agora antes que volte.", true, false)
        end
    end

    if missaoSalvar and not cachorroLevantado then
        if ticks % 10 == 0 then
            commands.run("effect give @e[tag=sw_dog] minecraft:glowing 3 0 true")
            commands.run("execute as @e[tag=sw_observer] at @s run tp @s ~ ~ ~ facing entity @p eyes")
            commands.run("execute at @e[tag=sw_observer] run particle minecraft:large_smoke ~ ~1.0 ~ 0.2 0.5 0.2 0.01 4")
            commands.run("execute at @e[tag=sw_dog] run particle minecraft:totem_of_undying ~ ~1.2 ~ 0.3 1.0 0.3 0.05 15")
            commands.run('title @p actionbar {"text":"SALVE SEU CACHORRO (Procure o brilho espectral)","color":"yellow","bold":true}')
        end

        pcall(function()
            local entidades = world.entities(5)
            if entidades then
                for _, ent in ipairs(entidades) do
                    if ent.type == "minecraft:wolf" then
                        cachorroLevantado = true
                        missaoSalvar = false
                        timerFuga2Min = 1
                        commands.run("data merge entity @e[tag=sw_dog,limit=1] {Sitting:0b,NoAI:0b,Invulnerable:1b}")
                        commands.run("kill @e[tag=sw_observer]")
                        tocarSom("minecraft:entity.wolf.bark", 1.0, 0.9)
                        msgJSON("red", "[" .. nomeCachorro .. "]: voce tem 2 minutos para tirarmos daqui", false, false)
                        break
                    end
                end
            end
        end)
    end

    if cachorroLevantado and not finalConcluido then
        timerFuga2Min = timerFuga2Min + 1
        local segundosRestantes = math.max(0, 120 - math.floor(timerFuga2Min / 20))

        if ticks % 20 == 0 then
            commands.run(string.format('title @p actionbar {"text":"FUJA! Tempo restante: %ds","color":"dark_red","bold":true}', segundosRestantes))
        end

        if timerFuga2Min == 240 and not portalCriado then
            portalCriado = true
            local px, py, pz = getPlayerPos()
            portalPos = {x = math.floor(px) + 12, y = math.floor(py), z = math.floor(pz)}

            commands.run(string.format("fill %d %d %d %d %d %d minecraft:air", portalPos.x - 2, portalPos.y, portalPos.z - 2, portalPos.x + 2, portalPos.y + 5, portalPos.z + 3))
            commands.run(string.format("fill %d %d %d %d %d %d minecraft:obsidian", portalPos.x - 2, portalPos.y - 8, portalPos.z - 2, portalPos.x + 2, portalPos.y - 1, portalPos.z + 3))
            commands.run(string.format("fill %d %d %d %d %d %d minecraft:obsidian", portalPos.x, portalPos.y, portalPos.z - 1, portalPos.x, portalPos.y + 4, portalPos.z + 2))
            commands.run(string.format("fill %d %d %d %d %d %d minecraft:air", portalPos.x, portalPos.y + 1, portalPos.z, portalPos.x, portalPos.y + 3, portalPos.z + 1))
            commands.run(string.format("setblock %d %d %d minecraft:fire", portalPos.x, portalPos.y + 1, portalPos.z))

            tocarSom("minecraft:block.portal.trigger", 1.0, 0.7)
            msgJSON("dark_purple", "volte ao seu universo antes que seja tarde", false, true)

            spawnarCopia(0, 0, -14, "sw_final_observer", true)
        end

        if portalCriado and ticks % 5 == 0 then
            commands.run("execute as @e[tag=sw_final_observer] at @s run tp @s ~ ~ ~ facing entity @p eyes")
            commands.run("execute at @e[tag=sw_final_observer] run particle minecraft:large_smoke ~ ~1.0 ~ 0.25 0.5 0.25 0.01 5")
        end

        if portalPos and not eventoDiaFeito["sacrificio"] then
            local px, _, pz = getPlayerPos()
            local dx = px - portalPos.x
            local dz = pz - portalPos.z
            local distPortal = math.sqrt(dx * dx + dz * dz)

            if not (distPortal > 6.5) then
                eventoDiaFeito["sacrificio"] = true
                commands.run(string.format("tp @e[tag=sw_dog] %d %d %d", portalPos.x - 2, portalPos.y, portalPos.z))
                commands.run("data merge entity @e[tag=sw_dog,limit=1] {Sitting:1b,NoAI:1b,Invulnerable:1b}")
                tocarSom("minecraft:entity.wolf.growl", 1.0, 0.6)
                msgJSON("red", "[" .. nomeCachorro .. "]: voce tem que voltar eu seguro ele", false, false)
            end
        end

        if portalPos and eventoDiaFeito["sacrificio"] then
            local px, _, pz = getPlayerPos()
            local dx = px - portalPos.x
            local dz = pz - portalPos.z
            local distPortal = math.sqrt(dx * dx + dz * dz)

            if not (distPortal > 2.4) then
                finalConcluido = true
                commands.run("execute at @e[tag=sw_dog] run tp @e[tag=sw_final_observer] ~ ~ ~")
                commands.run("execute at @e[tag=sw_dog] run particle minecraft:large_smoke ~ ~0.5 ~ 0.3 0.3 0.3 0.05 20")
                tocarSom("minecraft:entity.wolf.whine", 1.0, 0.5)

                commands.run("kill @e[tag=sw_dog]")
                commands.run("kill @e[tag=sw_final_observer]")
                commands.run(string.format("fill %d %d %d %d %d %d minecraft:air", portalPos.x, portalPos.y, portalPos.z - 1, portalPos.x, portalPos.y + 4, portalPos.z + 2))
                commands.run("execute at @p run spreadplayers ~ ~ 400 800 false @p")
                commands.run("effect give @p minecraft:blindness 4 1 true")
                commands.run("effect give @p minecraft:resistance 5 4 true")
                tocarSom("minecraft:block.portal.travel", 1.0, 0.8)
                msgJSON("white", "seu cachorro se sacrificou por voce agora voce vive sua vida solitaria de novo", false, true)
            end
        end

        if timerFuga2Min >= 2400 and not finalConcluido then
            finalConcluido = true
            mundoCorrompido = true
            commands.run("kill @e[tag=sw_dog]")
            commands.run("kill @e[tag=sw_final_observer]")
            msgJSON("dark_red", "O tempo acabou... O mundo foi corrompido.", false, true)
        end
    end
end)

events.on("player_death", function()
    if historiaIniciada and (perseguindo or (cachorroLevantado and not finalConcluido)) then
        perseguindo = false
        cachorroLevantado = false
        morreuNoDia6 = true
        mundoCorrompido = true

        msgJSON("dark_red", "parabens o seu cachorrinho nao sobrevivera", false, true)
        msgJSON("dark_red", "O MUNDO FOI CORROMPIDO", false, true)
        tocarSom("minecraft:entity.wolf.death", 1.0, 0.5)
        tocarSom("minecraft:entity.wither.spawn", 1.0, 0.4)

        commands.run("kill @e[tag=sw_dog]")
        commands.run("kill @e[tag=sw_stalker]")
        commands.run("kill @e[tag=sw_final_observer]")

        commands.run("execute at @p run fill ~-6 ~-1 ~-6 ~6 ~-1 ~6 minecraft:bedrock replace minecraft:grass_block")
        commands.run("execute at @p run fill ~-6 ~-1 ~-6 ~6 ~-1 ~6 minecraft:crying_obsidian replace minecraft:dirt")
        commands.run("execute at @p run fill ~-6 ~-1 ~-6 ~6 ~-1 ~6 minecraft:netherrack replace minecraft:stone")
        commands.run("time set midnight")
        commands.run("gamerule doDaylightCycle false")
    end
end)
