acQyhdDialog = commonDialog:new()

function acQyhdDialog:new(callBack)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    G_ap("public/acQyhd/acQyhd")
    return nc
end

function acQyhdDialog:initTableView()
    self.panelLineBg:setVisible(false)
    local function realSwitchSubTab(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true and sData.data.qyhd then
            acQyhdVoApi:updateData(sData.data.qyhd)
            self:initTitle()
        end
    end
    socketHelper:qyhd_refresh(realSwitchSubTab)
end

function acQyhdDialog:initTitle()
    G_addSp_noPlist(self.bgLayer,"public/acQyhd/ac_qyhd_bg.jpg",ccp(G_SW/2,G_SH-80),{anchorCcp=ccp(0.5,1)})
    local vo = acQyhdVoApi:getAcVo()
    local cfg = acQyhdVoApi:getCfg()
    local timeStr = activityVoApi:getActivityTimeStr(vo.st, vo.et)
    -- G_addLb(self.bgLayer,ccp(G_SW/2,G_SH-160),getlocal("activity_timeLabel"),20,{anchorCcp=ccp(0.5,1)})
    self.timeLb = G_addLb(self.bgLayer,ccp(G_SW/2,G_SH-80),timeStr,20,{anchorCcp=ccp(0.5,1)})

    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-50, G_SH-120), 3, "ac_qyhd_info",{anchorCcp=ccp(0.5,0.5)})

    local report = function()
        local cb = function(fn,data)
            local ret, sData = base:checkServerData(data)
            if ret == true and sData.data.qyhd.report then
                local record={}
                for k,v in pairs(sData.data.qyhd.report) do
                    local reward=FormatItem(v[2])
                    local color = {G_ColorWhite}
                    local titleS = getlocal("ac_qyhd_dc")
                    if #reward>1 then
                        titleS = getlocal("ac_qyhd_slc")
                    end
                    table.insert(record,{award=reward,desc=titleS,time=v[1],colorTb=color})
                end
                local function confirmHandler()
                end
                require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"
                acMingjiangpeiyangSmallDialog:showRewardsRecordDialog("TankInforPanel.png",CCSizeMake(550,G_VisibleSizeHeight-300),CCRect(130, 50, 1, 1),getlocal("activity_customLottery_RewardRecode"),record,false,self.layerNum+1,confirmHandler,true,10)
            end
        end
        socketHelper:qyhd_report(cb)
    end
    G_addBtn(self.bgLayer,self.layerNum,ccp(60,G_SH-130),"","ac_qyhd_log.png","ac_qyhd_log.png",report,{anchorCcp=ccp(0.5,0.5)})

    self.posTb = {
        {
            ccp(G_SW/2,G_SH-320)
        },
        {
            ccp(G_SW/2-80,G_SH-430),
            ccp(G_SW/2+80,G_SH-430)
        },
        {
            ccp(G_SW/2-160,G_SH-570),
            ccp(G_SW/2-60,G_SH-580),
            ccp(G_SW/2+60,G_SH-580),
            ccp(G_SW/2+160,G_SH-570)
        },
        {
            ccp(G_SW/2-250,G_SH-750),
            ccp(G_SW/2-150,G_SH-760),
            ccp(G_SW/2-50,G_SH-770),
            ccp(G_SW/2+50,G_SH-770),
            ccp(G_SW/2+150,G_SH-760),
            ccp(G_SW/2+250,G_SH-750)
        }
    }
    self.delTb = {{0.83},{0.33,0.66},{0.66,1,0.33,1},{0.33,0.66,0.33,1,0.66,0.33}}
    self.delTb2 = {{0.33},{0.83,0.17},{0.17,0.5,0.83,0.5},{0.83,0.17,0.83,0.5,0.17,0.83}}
    self.rewardNode = CCNode:create()
    self.rewardNode:setPosition(0,0)
    self.rewardNode:setAnchorPoint(ccp(0,0))
    self.bgLayer:addChild(self.rewardNode)
    self.selected = 0
    self.rewardLoc = {}
    self:refreshReward()
    local iconY = G_is5x(200, 120)
    local diamond1 = G_addSp(self.bgLayer,ccp(170,iconY),"IconGold.png",{anchorCcp=ccp(0.5,0.5)})
    local diamond2 = G_addSp(self.bgLayer,ccp(410,iconY),"IconGold.png",{anchorCcp=ccp(0.5,0.5)})
    local diamondLb1 = G_addLb(self.bgLayer,ccp(190,iconY),""..cfg.cost,G_getLS(20,16),{anchorCcp=ccp(0,0.5)})
    local diamondLb2 = G_addLb(self.bgLayer,ccp(430,iconY),""..cfg.mulCost,G_getLS(20,16),{anchorCcp=ccp(0,0.5)})
    local danchou = function()
        self.rewardLoc = {}
        self:refreshReward()
        local cb = function(fn,data)
            local ret, sData = base:checkServerData(data)
            if ret == true and sData.data.qyhd then
                acQyhdVoApi:updateData(sData.data.qyhd)
                G_dadian2("ac_qyhd_danchou",1)
                if sData.data.qyhd.reward then
                    playerVoApi:setGems(playerVoApi:getGems() - cfg.cost)
                    FormatItem2(sData.data.qyhd.reward,true,true)
                end
                if sData.data.qyhd.rewardLocation then
                    for i=1,#sData.data.qyhd.rewardLocation,1 do
                        local loc = sData.data.qyhd.rewardLocation[i]
                        local floor = 1
                        while loc > 0 do
                            if loc - cfg.chooseNums[floor] > 0 then
                                loc = loc - cfg.chooseNums[floor]
                                floor = floor + 1
                            else
                                break
                            end
                        end
                        table.insert(self.rewardLoc,{floor,loc})    
                    end
                    self:refreshReward()
                    self.isTouch = true
                    local touchDialogBg
                    local function touchDialog()
                        if self.isTouch~=nil then
                            self.rewardLoc = {}
                            self:refreshReward()
                            touchDialogBg:removeFromParentAndCleanup(true)
                        end
                    end
                    touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchDialog);
                    touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-1)
                    local rect=CCSizeMake(640,G_VisibleSizeHeight)
                    touchDialogBg:setContentSize(rect)
                    touchDialogBg:setOpacity(0)
                    touchDialogBg:setPosition(ccp(G_SW/2,G_SH/2))
                    self.bgLayer:addChild(touchDialogBg);
                end
            end
        end
        if self:checkSelect() then
            local params = {}
            params.content = getlocal("ac_qyhd_xhzscj",{cfg.cost,1})
            params.name = "ac_qyhd_cjts"
            local cb1 = function()
                socketHelper:qyhd_choujiang(cb,1)
            end
            if self:checkNeedPrompt(params.name)==true then
                G_showDailyPromptSmallDialog(self.layerNum+1,params,cb1)
            else
                cb1()
            end
        else
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_qyhd_myxwjl"),28)
        end
    end
    local slc = function()
        self.rewardLoc = {}
        self:refreshReward()
        local cb = function(fn,data)
            local ret, sData = base:checkServerData(data)
            if ret == true and sData.data.qyhd then
                acQyhdVoApi:updateData(sData.data.qyhd)
                G_dadian2("ac_qyhd_slc",1)
                if sData.data.qyhd.reward then
                    playerVoApi:setGems(playerVoApi:getGems() - cfg.mulCost)
                    FormatItem2(sData.data.qyhd.reward,true,true)
                end
                if sData.data.qyhd.rewardLocation then
                    for i=1,#sData.data.qyhd.rewardLocation,1 do
                        local loc = sData.data.qyhd.rewardLocation[i]
                        local floor = 1
                        while loc > 0 do
                            if loc - cfg.chooseNums[floor] > 0 then
                                loc = loc - cfg.chooseNums[floor]
                                floor = floor + 1
                            else
                                break
                            end
                        end
                        table.insert(self.rewardLoc,{floor,loc})    
                    end
                    self:refreshReward()
                    self.isTouch = true
                    local touchDialogBg
                    local function touchDialog()
                        if self.isTouch~=nil then
                            self.rewardLoc = {}
                            self:refreshReward()
                            touchDialogBg:removeFromParentAndCleanup(true)
                        end
                    end
                    touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchDialog);
                    touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-1)
                    local rect=CCSizeMake(640,G_VisibleSizeHeight)
                    touchDialogBg:setContentSize(rect)
                    touchDialogBg:setOpacity(0)
                    touchDialogBg:setPosition(ccp(G_SW/2,G_SH/2))
                    self.bgLayer:addChild(touchDialogBg);
                end
            end
        end
        if self:checkSelect() then
            local params = {}
            params.content = getlocal("ac_qyhd_xhzscj",{cfg.mulCost,10})
            params.name = "ac_qyhd_cjts"
            local cb1 = function()
                socketHelper:qyhd_choujiang(cb,10)
            end
            if self:checkNeedPrompt(params.name)==true then
                G_showDailyPromptSmallDialog(self.layerNum+1,params,cb1)
            else
                cb1()
            end
        else
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_qyhd_myxwjl"),28)
        end
    end
    local btnY = G_is5x(140, 60) 
    G_addBtn(self.bgLayer,self.layerNum,ccp(200,btnY),getlocal("ac_qyhd_dc"),"newUI_btn1.png","newUI_btn1.png",danchou,{anchorCcp=ccp(0.5,0.5)})
    G_addBtn(self.bgLayer,self.layerNum,ccp(440,btnY),getlocal("ac_qyhd_slc"),"newUI_btn2.png","newUI_btn2.png",slc,{anchorCcp=ccp(0.5,0.5)})
end

function acQyhdDialog:refreshReward()
    local vo = acQyhdVoApi:getAcVo()
    local cfg = acQyhdVoApi:getCfg()
    self.selected = 0
    self.rewardNode:removeAllChildrenWithCleanup(true)
    for k,v in pairs(self.posTb) do
        for kk,vv in pairs(v) do
            local select = function()
                local rpY = 530
                for m = k,#self.posTb,1 do
                    rpY = rpY - (math.ceil(#(FormatItem(cfg["p"..m]))/4)*160+50)
                end
                require "luascript/script/game/scene/gamedialog/activityAndNote/acQyhdChooseDialog"
                local openDialog=acQyhdChooseDialog:new()
                local sd = openDialog:init(self.layerNum+1, CCSizeMake(540,660),self,rpY)
                sceneGame:addChild(sd,self.layerNum+1) 
            end
            local btn,menu = G_addBtn(self.rewardNode,self.layerNum,vv,"","ac_qyhd_qyq"..k..".png","ac_qyhd_qyq"..k..".png",select,{anchorCcp=ccp(0.5,0.5),scale=0.8})
            local eff = G_addOneEff(self.rewardNode,self.posTb[k][kk],10,"ac_qyhd_eff",{anchorCcp=ccp(0.5,0.5),scale=0.8,isblend=true,blendInfo={GL_SRC_ALPHA,GL_ONE}})
            eff:setOpacity(0)
            for k1,v1 in pairs(self.rewardLoc) do
                if v1[1] == k and v1[2] == kk then
                    eff:runAction(CCFadeTo:create(0.3,255))
                    break
                end
            end
            if vo and vo.selected[k] and vo.selected[k][kk] and vo.selected[k][kk] ~= 0 then
                local item = FormatItem(cfg["p"..k],nil,true)[vo.selected[k][kk]]
                G_addItem(btn,self.layerNum,ccp(50,50),80,item,{anchorCcp=ccp(0.5,0.5),isShowNum=true,isNoBg=true})
                G_addSp(btn,ccp(75,75),"ac_qyhd_change.png",{anchorCcp=ccp(0.5,0.5),scale=1.25})
                self.selected = self.selected+1
            else
                G_addSp(btn,ccp(50,50),"ac_qyhd_add.png",{anchorCcp=ccp(0.5,0.5),scale=1.25})
            end
            local delay1 = CCDelayTime:create(self.delTb[k][kk])
            local cb = function()
                local move1 = CCMoveTo:create(1,ccp(0,5))
                local move2 = CCMoveTo:create(1,ccp(0,0))
                local move = CCSequence:createWithTwoActions(move1,move2)
                local scale1 = CCScaleTo:create(1,1.02*0.8,0.98*0.8)
                local scale2 = CCScaleTo:create(1,0.98*0.8,1.02*0.8)
                local scale = CCSequence:createWithTwoActions(scale1,scale2)
                local spawn = CCSpawn:createWithTwoActions(move,scale)
                local rep = CCRepeatForever:create(spawn)
                btn:runAction(rep)
            end
            local arr1 = CCArray:create()
            arr1:addObject(delay1)
            arr1:addObject(CCCallFunc:create(cb))
            local seq = CCSequence:create(arr1)
            btn:runAction(seq)
        end
    end
end

function acQyhdDialog:checkSelect()
    local vo = acQyhdVoApi:getAcVo()
    local cfg = acQyhdVoApi:getCfg()
    local totalNeed = 0
    for k,v in pairs(cfg.chooseNums) do
        totalNeed = totalNeed+v
    end
    return totalNeed == self.selected
end

function acQyhdDialog:checkNeedPrompt(name)
	local zoneId=base.curZoneID
    local uid=playerVoApi:getUid()
    local key=zoneId.."@"..uid.."@dailyPrompt".."@"..name
    local valueStr=CCUserDefault:sharedUserDefault():getStringForKey(key)
    if valueStr==nil or valueStr=="" then
    	return true 
    else
    	valueStr = tonumber(valueStr) or 0
    	if G_isToday(valueStr)==true then
	    	return false
	    else
	    	return true
	    end
    end
end

function acQyhdDialog:dispose()
    G_rp("public/acQyhd/acQyhd")
end