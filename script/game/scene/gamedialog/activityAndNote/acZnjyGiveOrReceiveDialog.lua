-- 周年集运祈求或者赠送字图的弹板
acZnjyGiveOrReceiveDialog=commonDialog:new()

function acZnjyGiveOrReceiveDialog:new(wordData, refreshFun)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.layerNum = nil -- 层级
    self.bgSize = nil
    self.wordData = wordData -- (1 ~ 5)
    self.refreshFun = refreshFun
    self.requestCD = 5 -- 请求字图的cd

    return nc
end

function acZnjyGiveOrReceiveDialog:showDialog(layerNum, wordData, refreshFun)
    local vo=acZnjyVoApi:getAcVo()
    self.layerNum = layerNum

    local function callFun(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            local openDialog=acZnjyGiveOrReceiveDialog:new(wordData, refreshFun)
            local tabTb = {}
            local vd = openDialog:init("panelBg.png",true,CCSizeMake(600,930),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabTb,nil,nil,getlocal("ac_znjy_lb7"),true,layerNum);
            sceneGame:addChild(vd,layerNum)
        end
    end
    socketHelper:friendsList(callFun) -- 请求好友列表
end

function acZnjyGiveOrReceiveDialog:initTableView()
    local vo=acZnjyVoApi:getAcVo()
    self.bgSize=CCSizeMake(530,800)

    -- 字图道具的key
    if vo.appear == 1 then
        self.wordKey = self.wordData
    elseif vo.appear == 2 or vo.appear == 3 then
        self.wordKey = (vo.appear - 1) * 6 + self.wordData
    elseif vo.appear == 4 then
        self.wordKey = 19 + self.wordData
    elseif vo.appear == 5 then
        self.wordKey = 26 + self.wordData
    elseif vo.appear == 6 then
        self.wordKey = 32 + self.wordData
    end

    local blackBkg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
    blackBkg:setTouchPriority(-(self.layerNum-1)*20-2)
    blackBkg:setAnchorPoint(ccp(0,0))
    blackBkg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    blackBkg:setOpacity(220)
    blackBkg:setPosition(ccp(0,0))
    self.bgLayer:addChild(blackBkg, 1)

    local bkg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png",CCRect(268, 50, 1, 1),function()end)
    bkg:setContentSize(self.bgSize)
    bkg:setAnchorPoint(ccp(0.5,0.5))
    bkg:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight*0.5))
    self.bgLayer:addChild(bkg, 2)
    self.bkg=bkg

    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end
    self.bgLayer:setOpacity(0)
    self.closeBtn:setOpacity(0)
    self.titleLabel:setString("")

    -- 标题
    local titleLb=GetTTFLabel(getlocal("ac_znjy_lb7"),G_t9)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.bgSize.width*0.5,self.bgSize.height-25))
    bkg:addChild(titleLb)

    local function exitCallback()
        PlayEffect(audioCfg.mouseClick)
        if self.refreshFun then
            self:refreshFun()
        end
        self:close()
    end

    -- 关闭按钮
    local closeBtnItem = GetButtonItem("newUI_closeBtn.png", "newUI_closeBtn.png", "newUI_closeBtn.png", exitCallback)
    closeBtnItem:setAnchorPoint(ccp(1, 1))
    closeBtnItem:setPosition(self.bgSize.width -15, self.bgSize.height  - 10)

    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 9)
    closeBtn:setPosition(0, 0)
    self.bkg:addChild(closeBtn)
    local fontSize = G_getLS(20, 16)

    -- 顶部的banner
    local topStr = "public/acZnjy/ac_znjy_smallBanner.jpg"
    if vo.appear == 5 then
        topStr = "public/acZnjy/ac_znjy_smallBanner_v5.png"
    end
    if vo.appear == 6 then
        topStr = "public/acZnjy/ac_znjy_smallBanner_v6.png"
    end
    local topBkg = G_addSp_noPlist(bkg, topStr, ccp(self.bgSize.width*0.5, self.bgSize.height - 55), {anchorCcp=ccp(0.5, 1), childNum=1})

    -- 今日可获得字图数
    local wordLeftReceiveNum = vo.acCfg.receiveLimit - vo.rec
    self.wordLeftReceiveNumLb = G_addWrapLb(topBkg, ccp(G_getW(topBkg)/2, G_getH(topBkg) - 5), getlocal("ac_znjy_lb6", {wordLeftReceiveNum}), fontSize, G_getW(topBkg) - 10, {anchorCcp=ccp(0.5, 1), lbType="center"})

    -- 字图的配置
    local rewardTb = FormatItem(vo.acCfg.p1, nil, true)
    local icon, iconScale = G_getItemIcon(rewardTb[self.wordData], 105, true, self.layerNum)
    icon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    icon:setAnchorPoint(ccp(0.5, 0.5))
    icon:setPosition(ccp(G_getW(topBkg)/2 - 10, G_getH(topBkg)/2 + 15))
    topBkg:addChild(icon)
    
    -- 某个字图数量
    local itemNum = vo.p["znjy_p"..self.wordKey] or 0
    local numLabel = GetTTFLabel("x"..FormatNumber(itemNum), 20/iconScale)
    numLabel:setAnchorPoint(ccp(1, 0))
    numLabel:setPosition(icon:getContentSize().width, 5)
    icon:addChild(numLabel, 1)
    self.numLabel = numLabel

    -- 分享
    local sendBtnPosY = 13
    local chatContent = getlocal("ac_znjy_lb8")
    local function sendReportHandler(tag,object)
        PlayEffect(audioCfg.mouseClick)
        if acZnjyVoApi:checkCanDraw() == true then
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("ac_znjy_lb23"), 28)
            do return end
        end
        self.requestCD = 0
        base.lastSendTime=base.serverTime
        local channelType=tag or 1
        
        local sender=playerVoApi:getUid()
        local senderName=playerVoApi:getPlayerName()

        if allianceVoApi:isHasAlliance() == false and channelType ~= 1 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_allianceshare_lab5"),28)
            do return end
        end

        local params=playerVoApi:getPlayerDataForChatMsg(channelType,2,chatContent)
        local wordID = self.wordKey -- 字图的道具key

        local function callback(rid)
            params["znjyShareData"] = {wordID = wordID, uid = sender, rid = rid, wordIndex = self.wordData}
            local aid=playerVoApi:getPlayerAid()
            if channelType==1 then
                chatVoApi:sendChatMessage(1,sender,senderName,0,"",params)
            elseif aid then
                chatVoApi:sendChatMessage(aid+1,sender,senderName,0,"",params)
            end
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_movgazh1_sendSuccess"),28)
        end
        acZnjyVoApi:requestWord(wordID, callback)
        
    end
    local worldItem=GetButtonItem("ac_znjy_btny.png","ac_znjy_btny.png","ac_znjy_btny.png",sendReportHandler,1,getlocal("alliance_send_channel_1"),fontSize)
    worldItem:setAnchorPoint(ccp(0.5, 0))
    local worldMenu=CCMenu:createWithItem(worldItem);
    worldMenu:setPosition(ccp(G_getW(topBkg)/2 - 100, sendBtnPosY))
    worldMenu:setTouchPriority(-(self.layerNum-1)*20-5);
    topBkg:addChild(worldMenu)
    self.worldItem = worldItem

    local allianceItem=GetButtonItem("ac_znjy_btnb.png","ac_znjy_btnb.png","ac_znjy_btnb.png",sendReportHandler,3,getlocal("alliance_send_channel_2"),fontSize)
    allianceItem:setAnchorPoint(ccp(0.5, 0))
    local allianceMenu=CCMenu:createWithItem(allianceItem);
    allianceMenu:setPosition(ccp(G_getW(topBkg)/2 + 90, sendBtnPosY))
    allianceMenu:setTouchPriority(-(self.layerNum-1)*20-5);
    topBkg:addChild(allianceMenu)
    self.allianceItem = allianceItem
    -- 赠送标题底图
    local botTitleBg = LuaCCScale9Sprite:createWithSpriteFrameName("ac_znjy_qz_titlebg.png",CCRect(32,13,1,2),function()end)
    botTitleBg:setContentSize(CCSizeMake(G_getLS(270,350),30))
    botTitleBg:setAnchorPoint(ccp(0.5, 1))
    bkg:addChild(botTitleBg,6)
    botTitleBg:setPosition(ccp(self.bgSize.width/2, topBkg:getPositionY() - G_getH(topBkg) - 5))
    -- 赠送字图标题
    G_addWrapLb(botTitleBg, ccp(G_getW(botTitleBg)/2, G_getH(botTitleBg)/2), getlocal("ac_znjy_lb17"), fontSize, G_getW(botTitleBg) - 10, {anchorCcp=ccp(0.5, 0.5), lbType="center"})

    -- 今日可赠送字图数
    local wordLeftGiveNum = vo.acCfg.sendLimit - vo.give
    self.wordLeftGiveNumLb = G_addWrapLb(bkg, ccp(self.bgSize.width/2, botTitleBg:getPositionY() - G_getH(botTitleBg) - 5), getlocal("ac_znjy_lb16", {wordLeftGiveNum}), fontSize, self.bgSize.width - 20, {anchorCcp=ccp(0.5, 1), lbType="center"})

    -- 底下的关闭按钮
    -- local btnHeight = 120
    -- local btnItem,bestHeroMenu=G_addBtn(self.bkg, self.layerNum, ccp(self.bgSize.width/2, btnHeight/2), getlocal("fight_close"), "ac_znjy_btnb.png", "ac_znjy_btnb.png", exitCallback, {touchNum=5, fsize=fontSize, anchorCcp=ccp(0.5,0.5)})


    self.tvH = self.wordLeftGiveNumLb:getPositionY() - G_getH(self.wordLeftGiveNumLb) - 15 --  - btnHeight
    self.cellHeight = 120
    self.mailListTb = friendMailVoApi:getFriendTb() -- 好友列表
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(self.bgSize.width, self.tvH), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(ccp(0, 5))
    self.tv:setMaxDisToBottomOrTop(120)
    self.bkg:addChild(self.tv, 2)

    -- 一个黑背景
    local blackBgHeight = self.tvH + 60
    local blackBg=LuaCCScale9Sprite:createWithSpriteFrameName("ac_jtczyl_cell_v3.png",CCRect(14,14,1,1), function()end)
    blackBg:setContentSize(CCSize(self.bgSize.width - 20,blackBgHeight))
    blackBg:setAnchorPoint(ccp(0.5,0))
    blackBg:setPosition(self.bgSize.width/2, 20)
    self.bkg:addChild(blackBg,0)
    
    -- 没好友的一个标签
    if SizeOfTable(self.mailListTb)==0 then
        local nameLb=GetTTFLabelWrap(getlocal("noMailList"),24,CCSizeMake(self.bkg:getContentSize().width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        nameLb:setAnchorPoint(ccp(0.5,0.5))
        nameLb:setPosition(ccp(self.bkg:getContentSize().width/2, self.tvH/2))
        self.bkg:addChild(nameLb, 2)
     end

    -- self:refreshData()
    return self.bgLayer
end

function acZnjyGiveOrReceiveDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return SizeOfTable(self.mailListTb)
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(self.bgSize.width,self.cellHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        self:loadCCTableViewCell(cell,idx)
        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then
    end
end

-- 好友赠送的cell
function acZnjyGiveOrReceiveDialog:loadCCTableViewCell(cell,idx,refresh)
    local vo = acZnjyVoApi:getAcVo()
    cell:setContentSize(CCSizeMake(self.bgSize.width-20, self.cellHeight))
    local fontSize = G_getLS(20, 16)
    local rect = CCRect(0, 0, 50, 50);
    local capInSet = CCRect(13, 13, 2, 2);

    local function cellClick(hd,fn,idx)
    end
    local headerSprie =LuaCCScale9Sprite:createWithSpriteFrameName("ac_znjy_qz_cellbg.png",capInSet,cellClick)
    headerSprie:setContentSize(CCSizeMake(self.bgSize.width - 40, self.cellHeight - 5))
    headerSprie:ignoreAnchorPointForPosition(false);
    headerSprie:setAnchorPoint(ccp(0, 0));
    headerSprie:setTag(1000+idx)
    headerSprie:setIsSallow(false)
    headerSprie:setTouchPriority(-(self.layerNum-1)*20-2)
    headerSprie:setPosition(ccp(20, cell:getContentSize().height-headerSprie:getContentSize().height));
    cell:addChild(headerSprie)

    -- 头像


    -- 名字
    local nameLb = G_addWrapLb(headerSprie, ccp(10, G_getH(headerSprie)/2), self.mailListTb[idx+1].nickname, fontSize, (G_getW(headerSprie) - 20)/2, {anchorCcp=ccp(0, 0.5), lbType="left"})
    -- local nameLb=GetTTFLabel(,fontSize)
    -- nameLb:setAnchorPoint(ccp(0,0.5))
    -- nameLb:setPosition(ccp(20,headerSprie:getContentSize().height/2))
    -- headerSprie:addChild(nameLb)

    -- 等级
    G_addLb(headerSprie, ccp(nameLb:getPositionX() + G_getW(nameLb) + 10, nameLb:getPositionY()), getlocal("fightLevel", {self.mailListTb[idx+1].level}), fontSize, {anchorCcp=ccp(0, 0.5)})

    -- 赠送按钮
    local function giveHandler()

        local function confirmFunc()
            local function requestCallback()
                self:updateUI()
            end
            acZnjyVoApi:giveWord(self.wordKey, self.mailListTb[idx+1].uid, nil, requestCallback)    
        end
        local rewardTb = FormatItem(vo.acCfg.p1, nil, true)
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirmFunc,getlocal("dialog_title_prompt"),getlocal("ac_znjy_lb25", {rewardTb[self.wordData].name, self.mailListTb[idx+1].nickname}),nil,self.layerNum+1,nil,nil,nil,getlocal("confirm"),getlocal("cancel"))
    end
    
    local btnGive =GetButtonItem("ac_znjy_btg.png","ac_znjy_btg.png","ac_znjy_btg.png",giveHandler,nil,getlocal("rechargeGifts_giveLabel"), fontSize)
    btnGive:setAnchorPoint(ccp(1,0.5))
    local btnGive=CCMenu:createWithItem(btnGive)
    btnGive:setTouchPriority(-(self.layerNum-1)*20-3)
    btnGive:setPosition(ccp(G_getW(headerSprie) - 10 ,G_getH(headerSprie)/2))
    headerSprie:addChild(btnGive,1)
end

function acZnjyGiveOrReceiveDialog:tick()
    local vo=acZnjyVoApi:getAcVo()
    if activityVoApi:isStart(vo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
        if self then
            self:close()
            do return end
        end
    end

    if acZnjyVoApi:checkCanDraw() == false then
        self.requestCD = self.requestCD + 1
        if self.requestCD >= 5 then
            self.allianceItem:setEnabled(true)
            self.worldItem:setEnabled(true)
        else
            self.allianceItem:setEnabled(false)
            self.worldItem:setEnabled(false)
        end
    end

end

function acZnjyGiveOrReceiveDialog:refreshData()
    local function requestCallback()
        self:updateUI()
    end
    acZnjyVoApi:requestInitData(requestCallback)
end

function acZnjyGiveOrReceiveDialog:hideMainUI()

end

function acZnjyGiveOrReceiveDialog:updateUI()
    local vo=acZnjyVoApi:getAcVo()
    local itemNum = vo.p["znjy_p"..self.wordKey]
    local wordLeftReceiveNum = vo.acCfg.receiveLimit - vo.rec
    local wordLeftGiveNum = vo.acCfg.sendLimit - vo.give
    self.numLabel:setString("x"..FormatNumber(itemNum))
    self.wordLeftReceiveNumLb:setString(getlocal("ac_znjy_lb6", {wordLeftReceiveNum}))
    self.wordLeftGiveNumLb:setString(getlocal("ac_znjy_lb16", {wordLeftGiveNum}))
    if self and self.tv then
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function acZnjyGiveOrReceiveDialog:dispose()
    self.allianceItem = nil
    self.worldItem = nil
    self.numLabel= nil
    self.wordLeftReceiveNumLb = nil
    self.wordLeftGiveNumLb = nil
    self.bkg = nil
    self.bgSize = nil
    self.layerNum = nil
    self.requestCD = nil
    self.wordData = nil
    self.wordKey = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self=nil
end