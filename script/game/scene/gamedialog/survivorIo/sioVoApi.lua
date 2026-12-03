sioVoApi = {
}

function sioVoApi:startGame(layerNum, chapterId, cacheTb)
	-- local sioFightScene = G_requireLua("game/scene/gamedialog/survivorIo/sioFightScene")
 --    local td = sioFightScene:create(layerNum)

 --    local fightScene = td:initFightScene(chapterId or 1)
 --    sceneGame:addChild(fightScene, layerNum)

    require "luascript/script/game/scene/gamedialog/survivorIo/sioFightScene"
    local td = sioFightScene:new(layerNum, chapterId or 1, cacheTb)
    local dialog = td:init("panelBg.png", true, CCSizeMake(600, 900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, nil, nil,"", true, layerNum)
    sceneGame:addChild(dialog, layerNum)
end