-- 远洋出征 队员部队详情
oceanExpeditionMemberTroopDialog=commonDialog:new()

function oceanExpeditionMemberTroopDialog:new(tid,uid,troop,operateCallBack,applyFlag)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
        
    nc.currentShow = 1

    nc.teamId = tid
    nc.memberId = uid
    nc.troop = troop
    nc.operateCallBack = operateCallBack
    nc.applyFlag = applyFlag

    return nc
end

function oceanExpeditionMemberTroopDialog:resetTab()
    self.panelLineBg:setAnchorPoint(ccp(0.5,1))
    self.panelLineBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-90)
    self.panelLineBg:setContentSize(CCSizeMake(self.panelLineBg:getContentSize().width,G_VisibleSizeHeight-115))
end

function oceanExpeditionMemberTroopDialog:initTableView()

    local troop = self.troop or oceanExpeditionVoApi:getMemberTroopInfo(self.teamId,self.memberId)

    heroVoApi:setHeroListForDisplay(1001,troop.heroList)

    local function callback(flag)
        self.currentShow=flag+1
    end
    G_addSelectTankLayer(1001,self.bgLayer,self.layerNum,callback,nil,nil,true)

    if troop and troop.troops then
        G_updateSelectTankLayer(1001,self.bgLayer,self.layerNum,1,troop.troops,troop.hero,troop.equip,troop.plane,troop.sequipSkill, troop.aitroops, troop.airship)
    end

    -- 可操作  批准  拒绝
    if self.operateCallBack and self.memberId~=playerVoApi:getUid() then
        
        local function operateCallBack(list)
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_successfulOperation"),28)
            if self.operateCallBack then
                self.operateCallBack(list)
            end
            self:close()
        end

        local btnMenu=CCMenu:create()

        if self.applyFlag==true then

            -- 拒绝
            local function refuseHandler()
                PlayEffect(audioCfg.mouseClick)
                oceanExpeditionVoApi:requestRefuseApplyTeam(operateCallBack,self.memberId)
            end
            local refuseItem=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",refuseHandler,nil,getlocal("oceanExpedition_team_join_6"),27)
            refuseItem:setAnchorPoint(ccp(0.5,0.5))
            refuseItem:setScale(0.85)
            refuseItem:setPosition(G_VisibleSizeWidth/4,100)
            
            -- 批准
            local function passHandler()
                PlayEffect(audioCfg.mouseClick)
                oceanExpeditionVoApi:requestPassApplyTeam(operateCallBack,self.memberId)
            end
            local passItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",passHandler,nil,getlocal("oceanExpedition_team_join_5"),27)
            passItem:setAnchorPoint(ccp(0.5,0.5))
            passItem:setScale(0.85)
            passItem:setPosition(G_VisibleSizeWidth*3/4,100)

            btnMenu:addChild(refuseItem)
            btnMenu:addChild(passItem)
        else
            -- 移除队员
            local function removeHandler()
                PlayEffect(audioCfg.mouseClick)
                local checkFlag,param = oceanExpeditionVoApi:checkCanSetTroops()
                if checkFlag>0 then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("oceanExpedition_setTroop_prompt_"..checkFlag,{param}),28)
                    self:tabClickColor(self.oldSelectedTabIndex)
                    do return end
                end
                oceanExpeditionVoApi:requestRemoveMember(operateCallBack,self.teamId,self.memberId)
            end
            local removeItem=GetButtonItem("BtnRecharge.png","BtnRecharge_Down.png","BtnRecharge_Down.png",removeHandler,nil,getlocal("removeBlackList"),27)
            removeItem:setAnchorPoint(ccp(0.5,0.5))
            removeItem:setScale(0.85)
            removeItem:setPosition(G_VisibleSizeWidth/2,100)

            btnMenu:addChild(removeItem)
        end

        btnMenu:setTouchPriority(-(self.layerNum-1)*20-4)
        btnMenu:setPosition(ccp(0,0))
        self.bgLayer:addChild(btnMenu,1)
    end
end

function oceanExpeditionMemberTroopDialog:showCompleted()
    G_hideAllCommonDialog(self)
end

function oceanExpeditionMemberTroopDialog:dispose()
    heroVoApi:setHeroListForDisplay(1001,nil)
    heroVoApi:clearTroops()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self.currentShow=nil
    self.operateCallBack = nil
    self = nil
    G_displayAllCommonDialog()
end




