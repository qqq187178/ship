--[[
	挑战
]]

local crazytankTowerChallengeDialog = class("crazytankTowerChallengeDialog", smallDialog:new())

function crazytankTowerChallengeDialog:dispose()
	crazytankVoApi:removeShowedDialog(self)
	G_rp("public/crazytank/crazytank_tower", 1)
	G_rp("public/crazytank/crazytank_mount", 1)
    G_rp("public/crazytank/crazytank_tower_icon", 1, true)

    eventDispatcher:dispatchEvent("crazytank.tower.main.refresh")
    
    eventDispatcher:removeEventListener("crazytank.tower.chall.refresh", self.refreshListener)
    self.refreshListener = nil
    
    eventDispatcher:removeEventListener("crazytank.tower.chall.close", self.closeListener)
    self.closeListener = nil

	self = nil
end

function crazytankTowerChallengeDialog:ctor(layerNum)
	crazytankVoApi:addShowedDialog(self)
	G_ap("public/crazytank/crazytank_tower", 1, true)
	G_ap("public/crazytank/crazytank_mount", 1, true)
    G_ap("public/crazytank/crazytank_tower_icon", 1, true)

    if self.bossId and self.bossId > 0 then
        -- G_rp(string.format("public/crazytank/CTB_Tk%d_Area2_Imgs", tonumber(self.bossId)))
    end

    self.slotsList = {}
    self.towerprop = crazytankVoApi:getTowerCfg().towerprop
    self.towerprop2 = crazytankVoApi:getTowerCfg().towerprop2

    self.isTouch=false
    self.isUseAmi=nil
    self.layerNum = layerNum 

    local size = CCSizeMake(574, 800 )
    local titleStr = getlocal("crazytank_tower_title")
    local titleCfg = {titleStr}
    self.bgLayer, self.titleLb = G_CreateCrazytank_SmallDialog1(size, titleCfg, handler(self, self.close) , self.layerNum, {addBlackBg = true})
    
    self.dialogLayer=CCLayer:create()
    self.bgSize=CCSizeMake(size.width,size.height)
    self:show()

    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setBSwallowsTouches(true);

    sceneGame:addChild(self.dialogLayer,self.layerNum)

    --提示
    local strTb, formatTb = {}, {}
	for k = 1, 7 do
		local str = getlocal("crazytank_tower_i_" .. k)

        table.insert(strTb, str)
        local format = {}
        table.insert(formatTb, format)
    end

    --提示
    local function showRuleInfo( )
        require "luascript/script/game/scene/gamedialog/tipShowSmallDialog"
        tipShowSmallDialog:showStrInfo(self.layerNum + 1, true, true, nil, 
            getlocal("dialog_title_prompt"),
             strTb, nil, nil, formatTb,nil,nil,{isCrazyTank=true})
    end

    local iPx =  G_getPx(self.titleLb) + G_getW(self.titleLb) + 23
    G_createBotton(self.titleLb:getParent(),ccp( iPx ,  G_getPy(self.titleLb) ),nil,"menuinfoicon.png","menuinfoicon.png","menuinfoicon.png",showRuleInfo, 
        1, -(self.layerNum - 1) * 20 - 10, 2, nil, ccp(0, 0.5))

    --背景
	local bg = G_addSp_noPlist(self.bgLayer, "public/crazytank/crazytank_tower_challbg.jpg", 
				ccp( G_getW(self.bgLayer) * 0.5, G_getH(self.bgLayer) - 57), {anchorCcp = ccp(0.5, 1)})

	self.bg = bg

	

	local onClickBuyProp = function()

        local towerchall = crazytankVoApi:getTowerChallCoinData()
        if towerchall.bc < towerchall.maxnum then --去买
            local b1 = crazytankVoApi:getB1()
            if b1 < towerchall.cost then --军费不足
                local tipStr = getlocal("activity_yrj_clownNotEnough", {getlocal("commonPropName_crazytank_p1")} )
                --飘字
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),
                        tipStr, 28)
            else
                local function onConfirm()
                    crazytankVoApi:sockRequest("tower.buycoin", {}, function ()
                        local tipStr = getlocal("vip_tequanlibao_goumai_success")
                        --飘字
                        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),
                                tipStr, 28)

                        -- playerVoApi:setB1(crazytankVoApi:getB1() - towerchall.cost )
                        eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "resources"})

                        self:refreshProp()
                    end)
                end

                local buyTipStr = getlocal("crazytank_tower_buy_chall_tip", { towerchall.cost, getlocal("crazytank_name_" .. self.towerprop2) }) 
                local limitStr = getlocal("ac_qshy_numkuo", {towerchall.bc, towerchall.maxnum })
                local tipStr = buyTipStr .. limitStr
                -- G_dailyConfirm("tower.chall.buy", tipStr, onConfirm, self.layerNum+1)

                smallDialog:showSureAndCancle("graybg", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), 
                        CCRect(168, 86, 10, 10), onConfirm, getlocal("dialog_title_prompt"), tipStr, nil, self.layerNum + 1)

            end
        else --购买次数没了
            local tipStr = getlocal("crazytank_tower_buy_chall_max")
            --飘字
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),
                    tipStr, 28)            
        end
	end
	--道具
	local propBg = G_addScale9Sp2(self.bg, ccp(30, G_getH(self.bg) - 20), "crazytank_tower_propbg.png", CCRect(10, 10, 1, 1),
     					CCSizeMake(100, 30), { callFun =onClickBuyProp , clickWait = true, touchNum = 10, layerNum = self.layerNum, anchorCcp = ccp(0, 0.5)})
	G_addSp3(propBg, ccp(0, G_getH(propBg) * 0.5 + 1), "crazytank_" ..self.towerprop2 .. ".png", { scale = 0.45, anchorCcp = ccp(0.5, 0.5)})
	--加号
	G_addSp3(propBg, ccp(G_getW(propBg) - 2, G_getH(propBg) * 0.5 ), "crazytank_addres.png", { anchorCcp = ccp(1, 0.5)})

	--数量
    self.propLb = G_addLb(propBg, ccp(G_getW(propBg) * 0.5 + 5 , G_getH(propBg) * 0.5), " ", 22, {anchorCcp = ccp(0.5, 0.5)})	

	--查看详情
	local detailLb = G_addLb(self.bg, ccp( G_getW(self.bg) - 5, G_getH(self.bg) - 20), getlocal("super_weapon_detail_info") , G_getLS(21, 18), {bold = true, anchorCcp = ccp(1, 0.5)})
    G_createBotton(self.bg,ccp( G_getPx(detailLb) - G_getW(detailLb) - 5 , G_getPy(detailLb) - 2 ),nil,"crazytank_tower_see.png","crazytank_tower_see.png","crazytank_tower_see.png", function() end, 
        				1, -(self.layerNum - 1) * 20 - 1, 2, nil, ccp(1, 0.5))
    local function onClickDetails( )
    	crazytankVoApi:openTowerDetailsDialog(self.layerNum + 1)
    end

    --加大下点击区域
    G_addSp3(self.bg, ccp( G_getPx(detailLb), G_getPy(detailLb) ), "crazytank_tower_see.png", { opacity = 0,  clickWait = true, callFun = onClickDetails, layerNum = self.layerNum, scaleX = 5, anchorCcp = ccp(1, 0.5)})
            
    --层
   	self.currentLb = G_addLb(self.bg, ccp( G_getW(self.bg) * 0.5, G_getH(self.bg) - 15), " " , G_getLS(21, 18), { fColor = ccc3(200,200,200), bold = true, anchorCcp = ccp(0.5, 0.5)})
    
	local onClickEnd = function()
        
        smallDialog:showSureAndCancle("graybg", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), 
            CCRect(168, 86, 10, 10), function()

            crazytankVoApi:sockRequest("tower.reset", {}, function ()
                local tipStr = getlocal("crazytank_tower_rbegin_succ")
                --飘字
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),
                        tipStr, 28)

                self:close()
            end)

        end, getlocal("dialog_title_prompt"), getlocal("crazytank_tower_rbegin_tip"), nil, self.layerNum + 1)
	end
	local btnStrInfo = {}
	      btnStrInfo[1] = getlocal("crazytank_tower_end")
	      btnStrInfo[3] = nil
	--结束
    self.endBtn = G_createBotton(self.bg,ccp( G_getW(self.bg) * 0.5, 10),btnStrInfo,"crazytank_tower_endbtn.png","crazytank_tower_endbtn.png","crazytank_tower_endbtn.png",onClickEnd, 
        				1, -(self.layerNum - 1) * 20 - 10, 2, nil, ccp(0.5, 0))
	
    --战利品 标题
    local titleSp = G_addSp3(self.bgLayer, ccp(G_getW(self.bgLayer) * 0.5, G_getPy(self.bg) - G_getH(self.bg) -1 ) , "crazytank_newtitlebg.png", {zorder = 1, anchorCcp = ccp(0.5,1)})
    G_addLb(titleSp, ccp(G_getW(titleSp) * 0.5, G_getH(titleSp) * 0.5 -1), getlocal("crazytank_tower_spoils"), 25, {bold = true, anchorCcp = Anchor.MiddleCenter})
    
    --列表背景
    local tvBgSize = CCSizeMake( G_getW(titleSp) -4, 250 )
    local tvBg = G_addScale9Sp2(self.bgLayer, ccp(G_getPx(titleSp), G_getPy(titleSp) - G_getH(titleSp) ) , "crazytank_newUIBg1.png", CCRect(4, 4, 1, 1),
     					tvBgSize, { opacity = 100, anchorCcp = ccp(0.5, 1)})

    
    --货币
	local propBg2 = G_addScale9Sp2(tvBg, ccp( G_getW(tvBg) - 10 , G_getH(tvBg) - 30), "crazytank_tower_propbg.png", CCRect(10, 10, 1, 1),
     					CCSizeMake(100, 30), {  anchorCcp = ccp(1, 0.5)})
	G_addSp3(propBg2, ccp(0, G_getH(propBg2) * 0.5 + 1), "crazytank_" ..self.towerprop .. ".png", { scale = 0.45, anchorCcp = ccp(0.5, 0.5)})

	--数量
    self.currencyLb = G_addLb(propBg2, ccp(G_getW(propBg2) * 0.5 + 5 , G_getH(propBg2) * 0.5), " ", 22, {anchorCcp = ccp(0.5, 0.5)})	

    local tvSize = CCSizeMake(G_getW(tvBg), G_getPy(propBg2) - G_getH(propBg2) * 0.5 - 10 )
    local cellSize = CCSizeMake( G_getW(tvBg),  tvSize.height * 0.5)
    self.rowNum = 4

    local function cellNumFunc()
        return math.ceil(SizeOfTable(self.slotsList) / self.rowNum)
    end

    --普通
	self.tv = G_createTableView(tvSize, cellNumFunc, cellSize, handler(self, self.tableCellAtIndex) )
    self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(0, 0)
    self.tv:setMaxDisToBottomOrTop(0)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    tvBg:addChild(self.tv)

	local onClickStart = function()

        --如果有为选择 打开选择页面
        if crazytankVoApi:checkTowerSpoils() then
            crazytankVoApi:openTowerSpoilsDialog(self.layerNum + 1)
            return
        end

        if crazyTankGuideMgr.isGuiding and crazyTankGuideMgr.curStep == 205 then
            crazyTankGuideMgr:endNewGuid()
        end 
    
        local fightFunc = function()
            --去闯关
            crazytankVoApi:sockRequest("tower.battle", {}, function (data)

                data.btype = 3

                local battleScene = G_requireLua("game/scene/crazytank/CrazytankBattleScene")
                battleScene:getInstance():init(data, self.layerNum + 2 )

                self:refreshPage()
            end)
        end

        if crazytankVoApi:checkTowerFight() then --需要消耗道具
            local propNum = crazytankVoApi:getPropNum(self.towerprop2)
            if propNum < 1 then --道具数量不够
                local tipStr = getlocal("activity_newTech_pNotEnought")
                --飘字
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tipStr, 28)
            else
                fightFunc()
            end
        else
            fightFunc()
        end
	end

	--开始
    self.startBtn = G_createBotton(self.bgLayer,ccp( G_getW(self.bgLayer) * 0.5, 40),nil,"crazytank_mount_get2.png","crazytank_mount_get_down2.png","crazytank_mount_get2.png",onClickStart, 
        				1, -(self.layerNum - 1) * 20 - 10, 2, nil, ccp(0.5, 0))
	
    self:refreshPage()


    self.refreshListener = function (event, data)
        self:refreshPage()
    end
    eventDispatcher:addEventListener("crazytank.tower.chall.refresh", self.refreshListener)  


    self.closeListener = function (event, data)
        self:close()
    end
    eventDispatcher:addEventListener("crazytank.tower.chall.close", self.closeListener)  

    if crazyTankGuideMgr.isGuiding and crazyTankGuideMgr.curStep == 200 then
        crazyTankGuideMgr:setGuideStepField(201, self.startBtn)
        crazyTankGuideMgr:setGuideStepField(205)
        crazyTankGuideMgr:toNextStep()
    end      
end

function crazytankTowerChallengeDialog:tableCellAtIndex(cell, cSize, idx, cellCount)
	local isize = 78
    local itemSpace = 30
    local firstPosX = G_getCenterSx(cSize.width, isize, self.rowNum, itemSpace)	

    for index = 1, self.rowNum do
    	local realIndex = idx * self.rowNum + index
    	local px = firstPosX + (2 * index - 1) * isize / 2 + (index - 1) * itemSpace - isize / 2
    	local headPos = ccp(px, cSize.height - 2 )

        local spoils = self.slotsList[realIndex]
        if spoils.unlock then 
            if spoils.id then --有战利品
                local qPic = "crazytank_eq" .. spoils.ra .. ".png"

                local onClickIconFunc = function()
                    self:removeBubble()

                    local nodePos = self.bgLayer:convertToNodeSpace(cell:convertToWorldSpace(headPos)) 
                    local bubPos = nil
                    local rect = nil
                    if self.rowNum == index then
                        bubPos = ccp(nodePos.x - 125 , nodePos.y)
                        rect = CCRect(13, 5, 1, 1)
                    else
                        bubPos = ccp(nodePos.x + 125 , nodePos.y)
                        rect = CCRect(40, 5, 1, 1)
                    end

                    local bubbleBg = G_addScale9Sp2(self.bgLayer, bubPos , "crazytank_buff_info_bubble.png", rect,
                                            CCSizeMake(290, 100), {  zorder = 10, anchorCcp = ccp(0.5, 0)})

                    G_addScale9Sp2(bubbleBg, getCenterPoint(bubbleBg), "crazytank_buff_info_bubble.png", rect,
                        CCSizeMake( G_VisibleSizeWidth * 3, G_VisibleSizeHeight * 3 ), { opacity = 0, layerNum = self.layerNum, callFun = handler(self, self.removeBubble), anchorCcp = ccp(0.5, 0.5)})
                   

                    --一条线
                    local lineSp = G_addSp3(bubbleBg, ccp(G_getW(bubbleBg) * 0.5, G_getH(bubbleBg) * 0.5 + 10 )  ,"crazytank_buff_info_line.png", { anchorCcp = ccp(0.5, 0.5)})

                    --名字
                    local nameStr = getlocal("crazytank_tower_spoils_name_" .. spoils.buff)
                    local valueStr = crazytankVoApi:formatAttributeValue(spoils.buff, spoils.buffvalue)
                    local desStr = getlocal("crazytank_tower_spoils_desc_" .. spoils.buff) .. " <rayimg>" .. valueStr .. "<rayimg>"
                    
                    G_addWrapLb2(bubbleBg, ccp( 10, G_getPy(lineSp) + 20), nameStr, G_getLS(21, 17), 200 , 
                        { bold = true, anchorCcp = ccp(0, 0.5), hAlignment = kCCTextAlignmentLeft, vAlignment = kCCVerticalTextAlignmentCenter})
                    
                    local desPos = ccp( 10, G_getPy(lineSp) - 20)
                    local lb, rh = G_addRichLabel(bubbleBg, desPos, desStr,
                                        {anchorCcp = ccp(0, 1), ft = G_getLS(21, 17), fw =  G_getW(bubbleBg) , 
                                        color = {G_ColorWhite, G_ColorGreen, G_ColorGreen, G_ColorGreen},
                                        kAlignment = kCCTextAlignmentLeft})
                    lb:setPositionY(desPos.y + rh * 0.5 )

                    -- G_addWrapLb2(bubbleBg, ccp( 10, G_getPy(lineSp) - 20), desStr, G_getLS(21, 17), G_getW(bubbleBg) , 
                    --     { bold = true, anchorCcp = ccp(0, 0.5), hAlignment = kCCTextAlignmentLeft, vAlignment = kCCVerticalTextAlignmentCenter})

                    --等级
                    local lvBg = G_addSp3(bubbleBg, ccp(G_getW(bubbleBg), G_getPy(lineSp) + 20 )  ,"crazytank_fumotimebg.png", { scaleX = 0.6 ,  anchorCcp = ccp(1, 0.5)})
                    G_addLb(bubbleBg, ccp(G_getW(bubbleBg) - 30, G_getPy(lineSp) + 20 ), getlocal("fightLevel", {spoils.lv}), G_getLS(21, 17), {  anchorCcp = ccp(1, 0.5)})

                    self.bubbleBg = bubbleBg
                end

                local qBg = G_addSp3(cell, headPos ,qPic, { callFun = onClickIconFunc ,
                        layerNum = self.layerNum, clickWait = true, touchNum = 1, anchorCcp = ccp(0.5, 1)})
                local spPic = "crazytank_tower_" .. spoils.buff .. ".png"
                local iconSp = G_addSp3(qBg,  getCenterPoint(qBg), spPic, { anchorCcp = ccp(0.5, 0.5)})
                iconSp:setScale(G_getW(qBg) / G_getW(iconSp))
                --等级
                G_addLb(qBg, ccp(G_getW(qBg) * 0.5,1), getlocal("fightLevel", {spoils.lv}), G_getLS(19, 19), {  anchorCcp = ccp(0.5, 0)})

            else
                G_addScale9Sp2(cell, headPos, "crazytank_air_change_bg.png", CCRect(20, 20, 1, 1),
                   CCSizeMake(isize, isize), { anchorCcp = ccp(0.5, 1)})

            end
        else --点了解锁

            local headBg = G_addScale9Sp2(cell, headPos, "crazytank_air_change_bg.png", CCRect(20, 20, 1, 1),
                         CCSizeMake(isize, isize), { anchorCcp = ccp(0.5, 1), callFun = handler(self, self.onClickBuySlot) ,
                                layerNum = self.layerNum, clickWait = true, touchNum = 1})
            G_addSp3(headBg,  getCenterPoint(headBg), "crazytank_new_lock.png", { anchorCcp = ccp(0.5, 0.5)})
        end
    end	
end

function crazytankTowerChallengeDialog:removeBubble()
    if self.bubbleBg then 
        self.bubbleBg:removeFromParentAndCleanup(true)
    end
    self.bubbleBg = nil
end

--去买槽
function crazytankTowerChallengeDialog:onClickBuySlot()
    local ret = crazytankVoApi:getTowerUnlockPay()
    local propNameStr = getlocal("crazytank_name_" .. ret.propId)
    local desStr = ret.pay .. propNameStr
    local tipStr = getlocal("crazytank_tower_unlock_tip", {desStr})

    smallDialog:showSureAndCancle("graybg", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), 
        CCRect(168, 86, 10, 10), function()

        local haveNum = crazytankVoApi:getPropNum(ret.propId)
        if haveNum < ret.pay then
            local tipStr = getlocal("activity_yrj_clownNotEnough", {propNameStr})
            --飘字
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),
                    tipStr, 28)    
        else
            crazytankVoApi:sockRequest("tower.buypos", {}, function ()
                local tipStr = getlocal("crazytank_tower_unlock_suc")
                --飘字
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),
                        tipStr, 28)

                self:refreshPage()
            end)
        end

    end, getlocal("dialog_title_prompt"), tipStr, nil, self.layerNum + 1)

end

--刷新道具
function crazytankTowerChallengeDialog:refreshProp()
    do
        local propNum = crazytankVoApi:getPropNum(self.towerprop)
        self.currencyLb:setString(FormatNumber(propNum))
    end

    do
        local propNum = crazytankVoApi:getPropNum(self.towerprop2)
        self.propLb:setString(FormatNumber(propNum))
    end
end

--刷新下页面
function crazytankTowerChallengeDialog:refreshPage()
    self:refreshProp()

    if not self.bossNode then
        self.bossNode = CCNode:create()
        self.bg:addChild(self.bossNode)
        self.bossNode:setPosition( G_getW(self.bg) * 0.5, G_getH(self.bg) - 230)
    end
    self.bossNode:removeAllChildrenWithCleanup(true)

    if self.bossId and self.bossId > 0 then
        -- G_rp(string.format("public/crazytank/CTB_Tk%d_Area2_Imgs", tonumber(self.bossId)))
    end

    self.bossId = crazytankVoApi:getTowerBossDetails().view[1]

    -- G_ap(string.format("public/crazytank/CTB_Tk%d_Area2_Imgs", tonumber(self.bossId)))

    local tankSp = crazytankVoApi:createTank(self.bossId, true)
    self.bossNode:addChild(tankSp)

    local fightLevel = crazytankVoApi:getTowerFightLevel()
    local currentStr = getlocal("super_weapon_challenge_floors", { fightLevel})
    self.currentLb:setString(currentStr)

    local surplusNum  = crazytankVoApi:getTowerSurplus()
    if self.endBtn and surplusNum <= 0 then
        self.endBtn:setEnabled(false)
    end

    self.slotsList = crazytankVoApi:getTowerMySpoils()
    if self.tv then
        self.tv:reloadData()
    end


    --开始按钮
    local btnLbTag = 1011
    local iconTag = 1012
    local btnLb = self.startBtn:getChildByTag(btnLbTag)
    if btnLb then btnLb:removeFromParentAndCleanup(true) end
    local iconSp = self.startBtn:getChildByTag(iconTag)
    if iconSp then iconSp:removeFromParentAndCleanup(true) end

    if crazytankVoApi:isTowerFinish() then
        self.startBtn:setEnabled(false)
        local lb = G_addLb(self.startBtn, ccp(G_getW(self.startBtn) * 0.5 , G_getH(self.startBtn) * 0.5), 
                        getlocal("equip_explore_complete"), G_getLS(25, 21), 
                        { fColor = ccc3(0, 0, 0), anchorCcp = ccp(0.5, 0.5)}) 
        lb:setTag(btnLbTag)

    else
        if crazytankVoApi:checkTowerFight() then
            local icon = G_addSp3(self.startBtn, ccp( G_getW(self.startBtn) * 0.5 + 5, G_getH(self.startBtn) - 12 ), "crazytank_" ..self.towerprop2 .. ".png", { scale = 0.3, anchorCcp = ccp(1, 0.5)})
            G_addLb(icon, ccp(G_getW(icon) + 2, G_getH(icon) * 0.5), "1", G_getLS(20, 20), {scale = 3.5, fColor = ccc3(0, 0, 0), anchorCcp = ccp(0, 0.5)}) 
            icon:setTag(iconTag)
            local lb = G_addLb(self.startBtn, ccp(G_getW(self.startBtn) * 0.5 , 17), 
                            getlocal("crazytank_tower_cha_again"), G_getLS(20, 20), {fColor = ccc3(0, 0, 0), anchorCcp = ccp(0.5, 0.5)}) 
            lb:setTag(btnLbTag)            
        else
            local btnStr = nil
            local passNum = crazytankVoApi:getTowerPass()
            if passNum > 0 then
                btnStr = getlocal("ac_xytz_btn_continue")
            else
                btnStr = getlocal("goStr2")
            end

            local lb = G_addLb(self.startBtn, ccp(G_getW(self.startBtn) * 0.5 , G_getH(self.startBtn) * 0.5), 
                            btnStr, G_getLS(25, 21), {fColor = ccc3(0, 0, 0), anchorCcp = ccp(0.5, 0.5)}) 
            lb:setTag(btnLbTag)
        end
    end

    --如果有为选择 打开选择页面
    if crazytankVoApi:checkTowerSpoils() then
        local openDialog = sceneGame:getChildByTag(10811)
        if openDialog then
            --已经打开了
        else
            crazytankVoApi:openTowerSpoilsDialog(self.layerNum + 1)
        end
    end
end

return crazytankTowerChallengeDialog
