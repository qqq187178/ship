lhljBoxBossSD=newSmallDialog:new()

function lhljBoxBossSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    nc.bkg = "BlackBg.png"
    nc.bkgRect = CCRectMake(2,2,2,2)
    self.selectglIndex = 1
    nc.dialogWidth = G_SW
    nc.dialogHeight = G_SH
    self.rateLbArr = {}
	return nc
end

function lhljBoxBossSD:initOtherParams(params)
    self.isWin = params.isWin or 2
end

function lhljBoxBossSD:initContent()
    self.bgLayer:setOpacity(0)
    self.closeBtnItem:setVisible(false)
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
    if self.titleBg then
        self.titleBg:setVisible(false)
    end

    local mask = G_addScale9Sp(self.bgLayer, ccp(0,0), "ac_lhlj_black_sc9.png", CCRect(5,5, 1, 1), CCSizeMake(G_SW,G_SH), {opacity = 0,layerNum = self.layerNum, anchorCcp = ccp(0,0)})

    local mw,mh = 578,885

    local bg = G_addSp_noPlist(self.bgLayer, "public/acLhlj/ac_lhlj_chapter_boss.png", ccp(G_SW /2,G_SH - 160), {anchorCcp=ccp(0.5,1)})
    self.bg = bg

    local titleBg = G_addSp(bg,ccp(mw / 2,G_getH(bg) + 4),"ac_lhlj_detail_tbg1.png",{anchorCcp = ccp(0.5,1)})
    local tlb = G_addWrapLb(titleBg,getCenterPoint(titleBg),getlocal("mainUI_btn_name_hdl"),G_getLS(22,20),G_getW(titleBg), {fColor = ccc3(37,57,64),anchorCcp=ccp(0.5,0.5), lbType="center"})
    
    local closeFunc = function()
        self:close()
    end

    G_addSp(titleBg,ccp(mw - 14,G_getH(titleBg) - 4),"ac_lhlj_close1.png",{callFun = closeFunc,layerNum = self.layerNum ,anchorCcp=ccp(1,1)})

    local curFubenId, saodNum, saodTs = acLhljBoxVoApi:getChallengeData()

    self.vo = acLhljBoxVoApi:getVo()

    self.cfg = acLhljBoxVoApi:getCfg()

    self.fubenList = acLhljBoxVoApi:getFuBenList()

    local function callBack(...)
        return self:eventHandler2(...)
    end
    local hd1= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(578,805),nil)
    self.tv:setPosition(ccp(28,25))
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.bg:addChild(self.tv,1)
end

function lhljBoxBossSD:eventHandler2(handler,fn,idx,cel)
    local cellH = 137
    if fn=="numberOfCellsInTableView" then
        return SizeOfTable(self.fubenList) 
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        tmpSize = CCSizeMake(578,cellH)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local cellData = self.fubenList[idx + 1]
        if cellData then
            local fubenId = self.fubenList[idx + 1]
            local fubenInfo = self.cfg.bossPve[fubenId]
            local curFubenId, saodNum, saodTs = acLhljBoxVoApi:getChallengeData()

            local bg = G_addScale9Sp(cell, ccp(0,cellH), "ac_lhlj_black_sc9.png", CCRect(5,5, 1, 1), CCSizeMake(522,124), {anchorCcp = ccp(0,1)})
            local quality_bg = G_addSp(bg,ccp(72,G_getH(bg) / 2),"ac_lhlj_boss_icon_bg" .. fubenInfo.quality .. ".png",{anchorCcp = ccp(0.5,0.5)})
            local icon = G_addSp(bg,ccp(G_getW(quality_bg) / 2 + 6,G_getH(quality_bg) / 2),"ac_lhlj_boss_hdl.png",{anchorCcp = ccp(0.5,0.5)})

            local status = 2 -- -1：已击败，1：扫荡，0：挑战，2：未解锁
            local btnStr = "ac_lhlj_btn_blue.png"   
            local btnTitle = getlocal("tankAtk")

            if fubenId == (curFubenId - 1) then
                status = 1
                btnTitle = getlocal("elite_challenge_raid_btn")
            elseif fubenId < (curFubenId - 1) then
                status = -1
            elseif fubenId == curFubenId then
                status = 0
                btnStr = "ac_lhlj_btn_yellow.png"
            end
    
            local rewardList = {}
            if status == 1 or status == -1 then
                rewardList = FormatItem(fubenInfo.repeatre)
            else
                rewardList = FormatItem(fubenInfo.re)
            end
            
            for k, v in pairs(rewardList) do
                local x = (k - 1) * (85 + 7) + 200
                local item1 = G_addItem(bg,self.layerNum,ccp(x,G_getH(bg) / 2),85,v,{islhlj = true,anchorCcp = ccp(0.5,0.5)})
            end

            local maxSaodNum = #fubenInfo.repeatcost
            local ownNum = playerVoApi:getGems()
            local costNum = fubenInfo.repeatcost[saodNum + 1] or fubenInfo.repeatcost[maxSaodNum]
             --攻击按钮
            local okFunc = function()
                if status == 0 then
                    local task = acLhljBoxVoApi:getCurTask()
                    local id = acLhljBoxVoApi:getTaskCfg(task[1]).id
                    -- if id < fubenInfo.tlv then
                    --     G_showTipsDialog(getlocal("crazytank_funcopen_tip", {fubenInfo.tlv - id}))
                    --     return 
                    -- end
                    acLhljBoxVoApi:sockRequest("battle.challenge", {}, function (data)
                        data.btype = 3
                        local battleScene = G_requireLua("game/scene/gamedialog/acLhljBox/battle/lhljBoxBattleScene")
                        battleScene:getInstance():init(data, self.layerNum + 1)
                        self:refreshList()
                    end)
                elseif status == 1 then --扫荡
                    if costNum > ownNum then
                        G_showTipsDialog(getlocal("crazytank_material_notenough", {getlocal("gem")}))
                        do return end
                    end
                    acLhljBoxVoApi:sockRequest("battle.raid", {num = saodNum + 1}, function (data)
                        if data.reward and next(data.reward) then
                            local rewardList = FormatItem(data.reward)
                            G_takeReward(rewardList, data, true)
                            local diffGems = playerVoApi:getGems()-costNum
                            playerVoApi:setValue("gems",diffGems)
                            eventDispatcher:dispatchEvent("shipFormation.ChangeGem", {type = "changeProp"})
                        end
                        self:refreshList()
                        -- eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "treasurebox_refresh"})
                        -- eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "resources"})
                    end)
                end
            end
            
            local attack_btn,a,titleLb = G_addBtn(bg,self.layerNum,ccp(G_getW(bg) - 9,G_getH(bg) / 2),btnTitle,btnStr,btnStr,okFunc,{scale = 0.75,anchorCcp=ccp(1,0.5)})
            local yjb =  G_addSp(bg,ccp(G_getW(bg) - 9,G_getH(bg) / 2),"ac_lhlj_boss_yjb.png",{anchorCcp = ccp(1,0.5)})
            local yjb_lb = G_addWrapLb(yjb,getCenterPoint(yjb),getlocal("elite_challenge_raid_3"),G_getLS(20,18),G_getW(yjb), {fColor = ccc3(51,51,51),anchorCcp=ccp(0.5,0.5), lbType="center"})
            titleLb:setColor(ccc3(51,51,51))

            yjb:setVisible(status == -1)
            attack_btn:setVisible(status ~= -1)
            attack_btn:setEnabled(status ~= 2)
          
            if status == 1 then
                if saodNum >= maxSaodNum then
                    attack_btn:setEnabled(false)
                end
                if costNum == 0 then    --免费扫荡
                
                else
                    titleLb:setPositionX(G_getW(attack_btn,true) / 2 - 10)
                    local data = acLhljBoxVoApi:getPropList()
                    local ct_cost = G_addItem(attack_btn,self.layerNum,ccp(G_getW(attack_btn) / 2 - 7,G_getH(attack_btn) / 2),40,data[1],{isNoBg = true,anchorCcp = ccp(0,0.5)})
                    local ct_proLb = G_addLb(attack_btn, ccp(G_getPx(ct_cost) + 40,G_getH(attack_btn) / 2),"x" ..FormatNumber(costNum),18 / 0.75,{fColor = ccc3(51,51,51),anchorCcp = ccp(0,0.5)})
                    -- ct_cost:setOpacity(0)
                    if costNum > ownNum then
                        ct_proLb:setColor(G_ColorRed)
                    end
                end
            end
            
        end
        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then

    end
end

function lhljBoxBossSD:refreshList()
    self.fubenList = acLhljBoxVoApi:getFuBenList()
    if self.tv and tolua.cast(self.tv, "LuaCCTableView") then
        self.tv = tolua.cast(self.tv, "LuaCCTableView")
        local recordPoint = self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function lhljBoxBossSD:dispose()
    G_rj("public/acLhlj/lhlj_battle_result_bg1.png")
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end




