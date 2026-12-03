--疯狂坦克场景
crazytankScene = {
    clayer = nil,
    isShowed = false,
}

function crazytankScene:show()
    self.isShowed = true
    local layerNum = 5

    self.clayer = CCLayer:create()
    self.clayer:setAnchorPoint(ccp(0, 0))
    self.clayer:setPosition(ccp(0, 0))
    sceneGame:addChild(self.clayer, 3)

    --屏蔽下层触摸
    local topForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end)
    topForbidSp:setContentSize(CCSizeMake(G_SW,G_SH))
    topForbidSp:setTouchPriority(-(layerNum - 1) * 20 - 1)
    topForbidSp:setAnchorPoint(ccp(0, 0))
    topForbidSp:setPosition(ccp(0, 0))
    topForbidSp:setVisible(false)
    self.clayer:addChild(topForbidSp)

    local crazytankDialog = G_requireLua("game/scene/gamedialog/crazytank/crazytankDialog")
    self.crazytankLayer = crazytankDialog:create(layerNum)
    self.crazytankLayer:setAnchorPoint(ccp(0, 0))
    self.crazytankLayer:setPosition(ccp(0, 0))
    self.clayer:addChild(self.crazytankLayer, layerNum)
    self.clayer:setVisible(true)
    self.clayer:setPosition(ccp(0, 0))
    base.pauseSync = true
end

function crazytankScene:tick()
    -- if self.crazytankLayer and tolua.cast(crazytankLayer, "CCLayer") and self.isShowed == true then
    --     if self.crazytankLayer and self.crazytankLayer.tick and type(self.crazytankLayer.tick) == "function" then
    --         self.crazytankLayer:tick()
    --     end
    -- end
    
    -- --开箱委托逻辑
    -- local curTs = base.serverTime
    -- if (curTs - (self.autoTs or 0)) >= 3 then --两秒钟开一次箱子
    --     if (not self.isShowed) and self.isCanAutoLottery and crazytankVoApi:isAutoLottery() then
    --         self.isCanAutoLottery = false
    --         self:doTreasureBoxLottery(function ( ... )
    --             self.isCanAutoLottery = true
    --         end)
    --     end
    --     self.autoTs = curTs
    -- end
end

function crazytankScene:doTreasureBoxLottery(doLotteryEndCallback)
--     if not self.auto then
--         self.auto = crazytankVoApi:getTreasureBoxAutoLotterySettings()
--     end

--     local num = self.auto.bn or 1 --一次性开启宝箱的数量
--     local eq = self.auto.eq or 1 --委托装备品质
--     local ew = self.auto.ew or 1 --被替换装备处理方式

--     local vo = crazytankVoApi:getVo()

--     if vo["p1"] < num then
--         G_showTipsDialog(getlocal("crazytank_boxnull"))
--         do return end
--     end
--     crazytankVoApi:sockRequest("box.lottery", {num = num, eq = eq}, function (data)
--         if self.isShowed then
--             do return end
--         end

--         local vo = crazytankVoApi:getVo()

--         if crazytankVoApi:isAutoLottery() and vo.lastlottery and next(vo.lastlottery) then
--             if crazytankVoApi:isAutoFinished(vo.lastlottery) then
--                 crazytankVoApi:setAutoLotteryStatus(false)
--                 G_showTipsDialog(getlocal("crazytank_autostoptip"))
--             else
--                 self:saleEquipHandle(ew, function (...)
--                     if self.isShowed then
--                         do return end
--                     end

--                     if crazytankVoApi:isAutoLottery() then
--                         if doLotteryEndCallback then
--                             doLotteryEndCallback()
--                         end
--                     end

--                 end)
--             end
--         end

--     end)
end

--出售或分解装备
-- function crazytankScene:saleEquipHandle(ew, callback)
--     crazytankVoApi:sockRequest("equip.sale", {ew = ew}, function (data)

--         if callback and type(callback) == "function" then
--             callback()
--         end

--     end)
-- end

function crazytankScene:fastTick()

end

function crazytankScene:setShow(layerNum)
    if self.clayer == nil then
        self:show(layerNum)
    end

    if portScene.clayer~=nil then
        if sceneController.curIndex==0 then
            portScene:setHide()
        elseif sceneController.curIndex==1 then
            mainLandScene:setHide()
        elseif sceneController.curIndex==2 then
            worldScene:setHide()
        end
        mainUI:setHide()
    end

    self.clayer:setVisible(true)
    self.clayer:setPosition(ccp(0, 0))

    -- if self.crazytankLayer and self.crazytankLayer.refresh and type(self.crazytankLayer.refresh) == "function" then
        
    --     if jumpResumeAction then
    --         print("jumpResumeAction ", jumpResumeAction )

    --         self.crazytankLayer:refresh()
    --     else
    --         local resumeAction = function()
    --             local curTs = base.serverTime
    --             local delayTime = 3
    --             if self.autoTs then
    --                 delayTime = curTs - (self.autoTs or 0)
    --                 if delayTime > 3 then
    --                     delayTime = 3
    --                 end

    --                 if delayTime <= 0.2 then
    --                     delayTime = 0.2
    --                 end
    --             end
                
    --             self.crazytankLayer:refresh(delayTime) --恢复动画
    --         end

    --         if crazytankVoApi:isAutoLottery() then --自动开
    --             local vo = crazytankVoApi:getVo()
    --             if vo.lastlottery and next(vo.lastlottery) then
    --                 if crazytankVoApi:isAutoFinished(vo.lastlottery) then
    --                     crazytankVoApi:setAutoLotteryStatus(false)

    --                     self.crazytankLayer:refresh() --不用恢复动画
    --                 else
    --                     self.auto = crazytankVoApi:getTreasureBoxAutoLotterySettings()
    --                     local ew = self.auto.ew or 1 --被替换装备处理方式
    --                     self:saleEquipHandle(ew, function (...)
     
    --                         resumeAction()
    --                     end)
    --                 end
    --             else
    --                 resumeAction()
    --             end
    --         else
    --             self.crazytankLayer:refresh()
    --         end
    --     end
    -- end

    self.isShowed = true
    self.isCanAutoLottery = false
end

function crazytankScene:setHide()
    if self.clayer ~= nil then
        self.clayer:setVisible(false)
        self.clayer:setPosition(ccp(999999, 999999))
    end

   

    self.isShowed = false
end

function crazytankScene:beforeHideHandler()
    -- local isAuto = crazytankVoApi:isAutoLottery()
    -- if crazytankVoApi:isHasLastLotteryEquip() and isAuto then
    --     local vo = crazytankVoApi:getVo()

    --     self.auto = crazytankVoApi:getTreasureBoxAutoLotterySettings()
        
    --     if crazytankVoApi:isAutoFinished(vo.lastlottery) then
    --         crazytankVoApi:setAutoLotteryStatus(false)
    --         G_showTipsDialog(getlocal("crazytank_autostoptip"))
    --     else
    --         self:saleEquipHandle(self.auto.ew, function ( ... )
                
    --             self.isCanAutoLottery = true

    --         end)
    --     end
    -- end
end

function crazytankScene:isVisible()
    return self.isShowed
end

function crazytankScene:dispose()
    base.pauseSync = false
    if crazyTankGuideMgr then
        crazyTankGuideMgr:clear()
    end

    if portScene.clayer~=nil then
        if sceneController.curIndex==0 then
            portScene:setShow()
        elseif sceneController.curIndex==1 then
            mainLandScene:setShow()
        elseif sceneController.curIndex==2 then
            worldScene:setShow()
        end
        mainUI:setShow()
    end

    if self.crazytankLayer and self.crazytankLayer.dispose and type(self.crazytankLayer.dispose) == "function" then
        self.crazytankLayer:dispose()
    end

    if self.clayer then
        self.clayer:removeFromParentAndCleanup(true)
        self.clayer=nil
    end

    self.isShowed = false
    self.auto = nil
    self.autoTs = nil
    self.crazytankLayer = nil
end
