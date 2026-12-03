acXnlhMyGiftDialog = smallDialog:new()

function acXnlhMyGiftDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.bgLayer = nil
    self.layerNum = nil
    return nc
end

function acXnlhMyGiftDialog:init(layerNum, dialogSize, acDialog, teamidx, teamInfo)
    self.layerNum = layerNum
    self.dialogSize = dialogSize
    self.acDialog = acDialog
    self.teamidx = teamidx
    self.teamInfo = teamInfo
    
    local vo = acXnlhVoApi:getAcVo()
    local cfg = acXnlhVoApi:getCfg()

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png", CCRect(268, 50, 1, 1),function()end)
    self.dialogLayer=CCLayer:create()
	self.bgLayer=dialogBg
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.bgSize=dialogSize
	self.bgLayer:setContentSize(self.bgSize)

    self.isTouch = true
    local function touchDialog()
        if self.isTouch~=nil then
            PlayEffect(audioCfg.mouseClick)
            self:close()
        end
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchDialog);
    touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(ccp(0,0))
    self.dialogLayer:addChild(touchDialogBg,1);
	
	self.dialogLayer:addChild(self.bgLayer,1)
	self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
	self.dialogLayer:setBSwallowsTouches(true)
    self.dialogLayer:setPosition(ccp(G_SW/2,G_SH/2))
    self.dialogLayer:setAnchorPoint(ccp(0.5,0.5))
    G_addLb(self.bgLayer,ccp(self.bgSize.width/2,self.bgSize.height-22),getlocal("ac_xnlh_lhxq"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})

    local function nilFunc()
    	self:close()
	end

    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",nilFunc,nil,nil,nil)
    closeBtnItem:setAnchorPoint(CCPointMake(0,1))    
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-9)
    closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width-8,self.bgSize.height-8))
    dialogBg:addChild(closeBtn)

    local nilcb = function()
        do return end
    end
    G_addSp(self.bgLayer,ccp(270,self.bgSize.height-50),"ac_xnlh_banner1.png",{anchorCcp=ccp(0.5,1),childNum=0,touchNum=4,callFun=nilcb})

    G_addSp(self.bgLayer,ccp(130,580),"ac_xnlh_box"..self.teamInfo.boxid..".png",{anchorCcp=ccp(0.5,0.5),noTouch=true,scale=0.73})

    -- local ret = function()
    --     self:close()
    -- end
    -- G_addBtn(self.bgLayer,self.layerNum,ccp(40,670),"","ac_xnlh_return.png","ac_xnlh_return.png",ret,{anchorCcp=ccp(0.5,0.5),scale=0.8})

    local posTb = {
        ccp(280,650),
        ccp(350,650),
        ccp(420,650),
        ccp(490,650),
        ccp(280,570),
        ccp(350,570),
        ccp(420,570),
        ccp(490,570),
    }

    local team = self.teamInfo
    local boxidx = team.boxid
    local boxcfg = cfg.numrewardList[boxidx]

    local gifts = FormatItem(boxcfg.r,nil,true)
    local mygift = team.myReward

    local gifts1 = {}
    for k,v in pairs(gifts) do
        v.num = v.num * mygift[k]
        if v.num > 0 then
            table.insert(gifts1,v)
        end
    end
    for k,v in pairs(gifts1) do
        G_addItem(self.bgLayer,self.layerNum,posTb[k],60,v,{anchorCcp=ccp(0.5,0.5),isShowNum=true})
    end
    G_addLb(self.bgLayer,ccp(380,500),getlocal("ac_xnlh_mySelect"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})

    G_addScale9Sp(self.bgLayer,ccp(270,290),"grayAlphaCommonBG.png",CCRect(0,0,0,0),CCSizeMake(520,320),{anchorCcp=ccp(0.5,0.5),childNum=0,noTouch=true})

    G_addSp(self.bgLayer,ccp(270,450),"newUI_titleBkg3.png",{anchorCcp=ccp(0.5,1)})
    G_addLb(self.bgLayer,ccp(270,450),getlocal("ac_xnlh_memNum",{#team.memList,5}),G_getLS(20,16),{anchorCcp=ccp(0.5,1)})

    local xq = function()
        self:toggleReward()
    end
    G_addBtn(self.bgLayer,self.layerNum,ccp(490,420),"","ac_xnlh_fdj.png","ac_xnlh_fdj.png",xq,{anchorCcp=ccp(0.5,0.5),scale=0.8})

    local callfun3 = function(cell,idx,cellH)
        self:tvHandler2(cell,idx,cellH)
    end
    local callfun4 = function(isMoved)
        self.isMoved = isMoved
    end
    self.tv1 = G_addTv(self.bgLayer,ccp(10,140),self.layerNum+1,CCSizeMake(520,270),callfun3,callfun4,120,#team.memList,{anchorCcp=ccp(0,0),noBound=true})

    G_addWrapLb(self.bgLayer,ccp(270,100),getlocal("ac_xnlh_yqDesc"),18,400,{anchorCcp=ccp(0.5,0.5),lbType="center",fColor=ccc3(227,139,105)})

    local cb1 = function()
        local sender=playerVoApi:getUid()
        local senderName=playerVoApi:getPlayerName()
        local cb1 = function()
            if self.lastTime ~= nil and (base.serverTime - self.lastTime) <= 5 then
                G_showTipsDialog(getlocal("kingBattle_requestMapPrompt1"))
                do return end
            end
            local params=playerVoApi:getPlayerDataForChatMsg(1,2,getlocal("activity_xnlh_title"))
            params["xnlhInviteData"] = {uid = sender, tid = self.teamInfo.teamid, bid = self.teamInfo.boxid, team=self.teamInfo}
            chatVoApi:sendChatMessage(1,sender,senderName,0,"",params)
            G_showTipsDialog(getlocal("shareSuccess"))
            self.lastTime = base.serverTime
        end
        local cb2 = function()
            if self.lastTime ~= nil and (base.serverTime - self.lastTime) <= 5 then
                G_showTipsDialog(getlocal("kingBattle_requestMapPrompt1"))
                do return end
            end
            local aid = playerVoApi:getPlayerAid()
            local params=playerVoApi:getPlayerDataForChatMsg(aid+1,2,getlocal("activity_xnlh_title"))
            params["xnlhInviteData"] = {uid = sender, tid = self.teamInfo.teamid, bid = self.teamInfo.boxid, team=self.teamInfo}
            chatVoApi:sendChatMessage(aid+1,sender,senderName,0,"",params)
            G_showTipsDialog(getlocal("shareSuccess"))
            self.lastTime = base.serverTime
        end
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),cb1,getlocal("dialog_title_prompt"),getlocal("ac_xnlh_xzfxfs"),nil,self.layerNum+2,nil,nil,cb2,getlocal("alliance_send_channel_1"),getlocal("alliance_send_channel_2"))
    end
    self.yqBtn = G_addBtn(self.bgLayer,self.layerNum,ccp(270,50),getlocal("unionDrill_invite"),"newUI_btn4.png","newUI_btn4.png",cb1,{anchorCcp=ccp(0.5,0.5)})

    local cb2 = function()
		if G_checkClickEnable()==false then
			do return end
		else
			base.setWaitTime=G_getCurDeviceMillTime()
		end
		PlayEffect(audioCfg.mouseClick)
        local cb1 = function(fn,data)
            local ret, sData = base:checkServerData(data)
            if ret == true then
                G_dadian2("ac_xnlh_buy"..boxidx,1)
                local acVo = acXnlhVoApi:getAcVo()
                acVo:updateSpecialData(sData.data.xnlh)
                self.yqBtn:setVisible(true)
                self.lqBtn:setVisible(false)
                if sData.data.xnlh.reward then
                    FormatItem2(sData.data.xnlh.reward,true,true)
                end
                if self.acDialog.tv then
                    self.acDialog.myteams = acXnlhVoApi:getMyTeams()
                    self.acDialog.tv:reloadData()
                end
                if self.acDialog ~= nil and self.acDialog.acDialog ~= nil and self.acDialog.acDialog.tv ~= nil then
                    self.acDialog.acDialog.myteams = acXnlhVoApi:getMyTeams()
                    self.acDialog.acDialog.tv:reloadData()
                end
            end
        end
        socketHelper:xnlh_reward(self.teamidx,cb1)

        print("领取礼物")
    end
    self.lqBtn = G_addBtn(self.bgLayer,self.layerNum,ccp(270,50),getlocal("daily_scene_get"),"newUI_btn6.png","newUI_btn6.png",cb2,{anchorCcp=ccp(0.5,0.5)})

    if team.got == true then
        self.yqBtn:setVisible(true)
        self.lqBtn:setVisible(false)
    else
        self.yqBtn:setVisible(false)
        self.lqBtn:setVisible(true)
    end

    self.showXq = false
    self.xqNode = CCNode:create()
    self.xqNode:setPosition(0,0)
    self.bgLayer:addChild(self.xqNode,6)

    return self.dialogLayer
end

function acXnlhMyGiftDialog:toggleReward()
    local vo = acXnlhVoApi:getAcVo()
    local cfg = acXnlhVoApi:getCfg()
    if self.showXq == true then
        self.showXq = false
        self.xqNode:removeAllChildrenWithCleanup(true)
    else
        self.showXq = true
        local nilfunc = function()
            do return end
        end
        G_addScale9Sp(self.xqNode,ccp(315,270),"ac_xnlh_rewardBg.png",CCRect(0,0,0,0),CCSizeMake(350,300),{anchorCcp=ccp(0.5,0.5),opacity=204,touchNum=5,callFun=nilfunc,layerNum=self.layerNum+1})
        local team = self.teamInfo
        local boxidx = team.boxid

        G_addWrapLb(self.xqNode,ccp(315,390),getlocal("ac_xnlh_jlxq"),G_getLS(20,16),300,{anchorCcp=ccp(0.5,0.5),lbType="center"})
        
        local reward = FormatItem(cfg["tp"..boxidx])

        local callfun = function(cell,idx,cellH)
            self:tvHandler(cell,idx,cellH,reward)
        end
        local callfun2 = function(isMoved)
            self.isMoved = isMoved
        end
        self.tv = G_addTv(self.xqNode,ccp(165,130),self.layerNum+1,CCSizeMake(300,240),callfun,callfun2,100,math.ceil(#reward/3),{anchorCcp=ccp(0,0),touchNum=7})
        local nilF = function()
            do return end
        end
        G_addScale9Sp(self.xqNode,ccp(165,130),"BlackAlphaBg.png",CCRect(0,0,0,0),CCSizeMake(300,150),{anchorCcp=ccp(0,1),touchNum=4,callFun=nilF,opacity=1})
        G_addScale9Sp(self.xqNode,ccp(165,370),"BlackAlphaBg.png",CCRect(0,0,0,0),CCSizeMake(300,150),{anchorCcp=ccp(0,0),touchNum=4,callFun=nilF,opacity=1})
    end
end

function acXnlhMyGiftDialog:tvHandler(cell,idx,cellH,reward)
    for i=1,3,1 do
        local index = idx*3+i
        if reward[index] == nil then
            do return end
        end
        G_addItem(cell,self.layerNum+1,ccp(100*i-50,50),80,reward[index],{anchorCcp=ccp(0.5,0.5),isShowNum=true,touchNum=6})
    end
end

function acXnlhMyGiftDialog:tvHandler2(cell,idx,cellH)
    local vo = acXnlhVoApi:getAcVo()
    local cfg = acXnlhVoApi:getCfg()
    local team = self.teamInfo
    local mems = team.memList
    local member = mems[idx+1]
    local nilFunc = function()
        do return end
    end
    local photoSp = playerVoApi:getPlayerPhotoSpGroup(member.h1,{member.h2,member.h3},"Icon_BG.png",nilFunc)
    photoSp:setPosition(60,60)
    photoSp:setAnchorPoint(ccp(0.5,0.5))
    cell:addChild(photoSp)

    G_addLb(cell,ccp(120,70),member.name,18,{anchorCcp=ccp(0,0.5),fColor=ccc3(101,227,254)})
    local boxidx = team.boxid
    local boxcfg = cfg.numrewardList[boxidx]

    local gifts = FormatItem(boxcfg.r,nil,true)
    for k1,v1 in pairs(member.gift) do
        if v1.open == 0 then
            local cb = function()
                if math.abs(G_getCurDeviceMillTime()-base.setWaitTime)<=1600 then
                    do return end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                if member.name == playerVoApi:getPlayerName() then
                    local cb1 = function(fn,data)
                        local ret, sData = base:checkServerData(data)
                        if ret == true then
                            if sData.data.xnlh.reward then
                                FormatItem2(sData.data.xnlh.reward,true,true)
                            end
                            local cb2 = function()
                                local acVo = acXnlhVoApi:getAcVo()
                                acVo:updateSpecialData(sData.data.xnlh)
                                local teams = acXnlhVoApi:getMyTeams()
                                self.teamInfo = teams[self.teamidx]
                                local recordPoint=self.tv1:getRecordPoint()
                                self.tv1:reloadData()
                                self.tv1:recoverToRecordPoint(recordPoint)
                                if self.acDialog.tv then
                                    self.acDialog.myteams = acXnlhVoApi:getMyTeams()
                                    self.acDialog.tv:reloadData()
                                end
                                if self.acDialog ~= nil and self.acDialog.acDialog ~= nil and self.acDialog.acDialog.tv ~= nil then
                                    self.acDialog.acDialog.myteams = acXnlhVoApi:getMyTeams()
                                    self.acDialog.acDialog.tv:reloadData()
                                end
                            end
                            G_addOneEff(cell,ccp(210+65*k1,60),8,"ac_xnlh_openBox",{anchorCcp=ccp(0.5,0.5),isOne=true,callBack=cb2,blendInfo={GL_SRC_ALPHA,GL_ONE}})
                        end
                    end
                    socketHelper:xnlh_giftreward(self.teamidx,k1,cb1)
                end
            end
            G_addSp(cell,ccp(210+65*k1,60),"iconBg_blue.png",{anchorCcp=ccp(0.5,0.5),scale=0.6})
            G_addBtn(cell,self.layerNum,ccp(210+65*k1,60),"","ac_xnlh_random.png","ac_xnlh_random.png",cb,{anchorCcp=ccp(0.5,0.5),touchNum=3})
        else
            G_addItem(cell,self.layerNum,ccp(210+65*k1,60),60,FormatItem(v1.r)[1],{anchorCcp=ccp(0.5,0.5),isShowNum=true})
        end
    end
    
    G_addScale9Sp(cell,ccp(0,0),"ac_xnlh_line.png",CCRect(0,0,0,0),CCSizeMake(520,2),{anchorCcp=ccp(0,0),noTouch=true})
end