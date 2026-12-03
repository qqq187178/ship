-- 抵抗叛军（个人奖励领取弹板）
defenceEnemyPersonalRewardSD=smallDialog:new()

function defenceEnemyPersonalRewardSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function defenceEnemyPersonalRewardSD:init(bgSrc, size, layerNum, titleStr, closeCallBack)
    
    self.layerNum=layerNum


    local function nilFunc()

    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgSrc,CCRect(134,100,2,1),nilFunc)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgSize=size
    self.bgLayer:setContentSize(size)

    -- 个人积分奖励信息
    self.pRewardData = defenceEnemyVoApi:getAllRewardInfo()

    local function close()
        if G_checkClickEnable()==false then
          do
              return
          end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end 
        PlayEffect(audioCfg.mouseClick)
        if closeCallBack then
            closeCallBack()
        end
        return self:close()
    end
    local closeBtnItem = GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",close,nil,nil,nil);
    closeBtnItem:setPosition(ccp(0,0))
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
     
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-7)
    self.closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width,self.bgSize.height-closeBtnItem:getContentSize().height))
    self.bgLayer:addChild(self.closeBtn,2)

    -- 标题
    local tfs = G_getLS(24,20)
    local titleLb=GetTTFLabelWrap(titleStr,tfs,CCSizeMake(400,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    local posX = titleLb:getContentSize().width/2 - (self.bgSize.width/2 - closeBtnItem:getContentSize().width)
    if posX < 0 then
        posX = 0
    end
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.bgSize.width/2 - posX,self.bgSize.height-23))
    dialogBg:addChild(titleLb,1)
    titleLb:setColor(G_ColorYellowPro)

    -- 黑背景
    local blackBgPosY = 90
    local function nilFunc()
    end
    local blackBgHeight = self.bgSize.height - 50 - blackBgPosY
    local blackBg=LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilFunc)
    blackBg:setContentSize(CCSize(self.bgSize.width - 4, blackBgHeight))
    blackBg:setAnchorPoint(ccp(0.5,0))
    blackBg:setPosition(self.bgSize.width/2, blackBgPosY)
    blackBg:setOpacity(180)
    self.bgLayer:addChild(blackBg, 1)

    -- 上面的积分值
    local descBg = G_addSp(self.bgLayer, ccp(self.bgSize.width/2, self.bgSize.height - 50), "tacLottery_bar.png", {anchorCcp=ccp(0.5, 1)})
    local curPTotalScore = defenceEnemyVoApi:getPScore()
    local desc = G_addWrapLb(descBg, getCenterPoint(descBg), getlocal("rebelReactor_lb7", {curPTotalScore}), G_getLS(20,18), G_getW(descBg) - 20, {anchorCcp=ccp(0.5, 0.5), childNum=1, lbType="center", fColor=ccc3(254, 245, 208)})
    descHeight = G_getH(descBg)

    -- 一键领取按钮
    local function touchItem(tag,object)
        local function refreshFunc()
            self:updateUI()
        end
        defenceEnemyVoApi:getBatchPScoreReward(refreshFunc)
    end
    local menuItem=GetButtonItem("ac_common_btn17.png","ac_common_btn18.png","ac_common_btn18.png",touchItem,1000,getlocal("ac_lphm_lab4"),G_getLS(20, 18))
    menuItem:setEnabled(true);
    local menu=CCMenu:createWithItem(menuItem);
    menu:setPosition(ccp(self.bgSize.width/2, blackBgPosY/2))
    menu:setTouchPriority(-(self.layerNum-1)*20-7);
    self.bgLayer:addChild(menu,3)

    -- tv
    local tvHeight = descBg:getPositionY() - descHeight - 10 - blackBgPosY
    local cellHeight = 150
    local cellNum = self:getCellNum()
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(0,blackBgPosY + 5), self.layerNum, CCSizeMake(self.bgSize.width, tvHeight), callFun, callFun2, cellHeight, cellNum, {childNum = 3})
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)

    -- 防止点穿
    local function nilFunc()
    end
    G_addScale9Sp(self.bgLayer, ccp(self.bgSize.width/2, descBg:getPositionY()-G_getH(descBg)), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(self.bgSize.width, G_SH), {anchorCcp=ccp(0.5,0), opacity=0, touchNum=5,layerNum=self.layerNum,callFun=nilFunc})

    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilFunc);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1);

    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setPosition(ccp(0,0))
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)
    return self.dialogLayer
    
end

function defenceEnemyPersonalRewardSD:tvHandler(cell,idx,cellH)
    local cellIndex = idx + 1
    local singleRewardData = self.pRewardData[cellIndex] -- 奖励数据
    local singleRewardState = defenceEnemyVoApi:getPRewardState(singleRewardData.originIndex) -- 奖励领取状态
    local bkgW = self.bgSize.width - 10
    local bkgH = cellH - 10
    -- 奖励背景
    local cellBkg = G_addScale9Sp(cell, ccp(self.bgSize.width/2, cellH), "acDE_cellBkg.png", CCRect(15, 15, 1, 1), CCSizeMake(bkgW, bkgH), {anchorCcp=ccp(0.5, 1)})

    -- 标题
    local titleBgStr = "ladder_shop_name_bg.png"
    local titleBg = G_addSp(cellBkg, ccp(0, bkgH), titleBgStr, {anchorCcp=ccp(0,1)})
    local conditionStr = getlocal("rebelReactor_lb8", {singleRewardData.cfg.score}) -- 获得奖励需要的积分值
    local rewardTitle = G_addWrapLb(titleBg, ccp(10, G_getH(titleBg)/2), conditionStr, G_getLS(22,18), bkgW - 20 , {anchorCcp=ccp(0, 0.5)})

    -- 奖励
    local award = FormatItem(singleRewardData.cfg.r, true, true)
    for j = 1, #award do
        local icon, iconScale = G_getItemIcon(award[j], 80, true, self.layerNum)
        icon:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
        icon:setAnchorPoint(ccp(0, 0.5))
        icon:setPosition(ccp(15 + (j - 1) * 90, 55))
        cellBkg:addChild(icon, 1)
        if award[j].type == "p" then
            G_showPropDetail2(award[j].key, icon, nil, nil, self.layerNum, nil, -326, nil, -(self.layerNum - 1) * 20 - 6)
        end
        
        local numLabel = GetTTFLabel("x"..FormatNumber(award[j].num), 20 / iconScale)
        numLabel:setAnchorPoint(ccp(1, 0))
        numLabel:setPosition(icon:getContentSize().width - 10, 5)
        icon:addChild(numLabel, 1)
    end

    -- 领奖按钮及文字
    local btnX = bkgW - 90
    local btnY = 75

    local btnPic1, btnPic2 = "common_sg_btn.png", "common_sg_btnDown.png"
    local btnStr = getlocal("daily_scene_get")
    if singleRewardState == 2 then -- 领过的
        btnStr = getlocal("activity_hadReward")
    end
    local function getPersonalReward()
        -- 刷新
        local function refreshFunc()
            self:updateUI()
        end
        defenceEnemyVoApi:getPScoreReward(singleRewardData.originIndex, refreshFunc)
    end
    
    local rewardBtn = G_addBtn(cellBkg, self.layerNum+1, ccp(btnX, btnY), btnStr, btnPic1, btnPic2, getPersonalReward, {touchNum=5, anchorCcp=ccp(0.5, 0.5), childNum=1})
    if singleRewardState == 0 or singleRewardState == 2 then
        rewardBtn:setEnabled(false)
    end
end

function defenceEnemyPersonalRewardSD:getCellNum()
    local cellNum = 0
    local pRewardGroup = defenceEnemyVoApi:getCurGroupPRewardConfig()
    if pRewardGroup then
        cellNum = #pRewardGroup
    end
    return cellNum
end

function defenceEnemyPersonalRewardSD:updateUI()
    if self and self.tv then
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function defenceEnemyPersonalRewardSD:dispose()
    self.layerNum = nil
    self.pRewardData = nil

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
	end
	if self.dialogLayer~=nil then
        self.dialogLayer:removeFromParentAndCleanup(true)
        self.dialogLayer = nil
    end
    self = nil
end