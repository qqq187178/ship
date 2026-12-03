local survivorIoDialog = class("survivorIoDialog", commonDialog:new())

function survivorIoDialog:ctor(layerNum)
    G_ap("public/acPlaneGame/acPlaneGame")
    G_ap("public/acPlaneGame/acPlaneGame2")

    self.layerNum = layerNum
    -- self:setIsActivity(true)
end

function survivorIoDialog:dispose()
    PlayBackGroundEffect(audioCfg.backGround)
    G_rp("public/acPlaneGame/acPlaneGame")
    G_rp("public/acPlaneGame/acPlaneGame2")
    self = nil
end

function survivorIoDialog:initTableView()
    local function startFun(tag)
        print("tag.....", tag)
        local sioFightScene = G_requireLua("game/scene/gamedialog/survivorIo/sioFightScene")
        local td = sioFightScene:create(self.layerNum + 1)

        local chapterId=1
        local playerId=tag

        local fightScene = td:initFightScene(chapterId, playerId)
        sceneGame:addChild(fightScene, self.layerNum + 1)

        self:close()
    end

    local startBtn = G_createBotton(self.bgLayer, ccp(G_SW * 0.5, 106), {"单弹道/连发/索敌", G_getLS(22, 18)}, "newUI_btn5.png", "newUI_btn5.png", "newUI_btn5.png", startFun, 0.7, -(self.layerNum - 1) * 20 - 2, nil, 1)

    local startBtn2 = G_createBotton(self.bgLayer, ccp(G_SW * 0.5, 206), {"多弹道/连发/固定角度", G_getLS(22, 18)}, "newUI_btn5.png", "newUI_btn5.png", "newUI_btn5.png", startFun, 0.7, -(self.layerNum - 1) * 20 - 2, nil, 2)

    local startBtn3 = G_createBotton(self.bgLayer, ccp(G_SW * 0.5, 306), {"存弹", G_getLS(22, 18)}, "newUI_btn5.png", "newUI_btn5.png", "newUI_btn5.png", startFun, 0.7, -(self.layerNum - 1) * 20 - 2, nil, 5)

    local startBtn4 = G_createBotton(self.bgLayer, ccp(G_SW * 0.5, 406), {"范围爆炸", G_getLS(22, 18)}, "newUI_btn5.png", "newUI_btn5.png", "newUI_btn5.png", startFun, 0.7, -(self.layerNum - 1) * 20 - 2, nil, 4)

    local startBtn5 = G_createBotton(self.bgLayer, ccp(G_SW * 0.5, 506), {"360度索敌", G_getLS(22, 18)}, "newUI_btn5.png", "newUI_btn5.png", "newUI_btn5.png", startFun, 0.7, -(self.layerNum - 1) * 20 - 2, nil, 6)

    local startBtn6 = G_createBotton(self.bgLayer, ccp(G_SW * 0.5, 606), {"导弹追踪", G_getLS(22, 18)}, "newUI_btn5.png", "newUI_btn5.png", "newUI_btn5.png", startFun, 0.7, -(self.layerNum - 1) * 20 - 2, nil, 3)

end

return survivorIoDialog