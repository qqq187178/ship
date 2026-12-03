-- 抵抗叛军（活动开启提示弹板）
defenceEnemyOpenConfirmSD=smallDialog:new()

function defenceEnemyOpenConfirmSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function defenceEnemyOpenConfirmSD:init(bgSrc, size, layerNum, titleStr, btnStr, btnEnabled, closeCallBack)
    
    self.layerNum=layerNum

    local function nilFunc()

    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgSrc,CCRect(134,100,2,1),nilFunc)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgSize=size
    self.bgLayer:setContentSize(size)

    local function close()
        if G_checkClickEnable()==false then
          do
              return
          end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end 
        PlayEffect(audioCfg.mouseClick)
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

    local bottomHeight = 120
    -- 黑背景
    local function nilFunc()
    end
    local blackBgHeight = self.bgSize.height - 40 - bottomHeight

    local blackBg = G_addScale9Sp(dialogBg, ccp(self.bgSize.width/2, bottomHeight), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(self.bgSize.width - 10, blackBgHeight), {anchorCcp=ccp(0.5, 0), opacity=180, touchNum=4,layerNum=self.layerNum,callFun=nilFunc})
    -- 提示
    G_addWrapLb(blackBg, getCenterPoint(blackBg), getlocal("rebelReactor_lb14", {defenceEnemyVoApi:getFightTimeCfg()[1], defenceEnemyVoApi:getFightTimeCfg()[2]}), G_getLS(20,16), G_getW(blackBg) - 20, {anchorCcp=ccp(0.5, 0.5), childNum=1, lbType="left", fColor=G_ColorBlue})

    -- 开启按钮
    local function touchItem(tag,object)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        
        -- 不在开启时间内
        local openSt, openEt = defenceEnemyVoApi:getOpenTimeStage()

        local acDays = defenceEnemyVoApi:getAcNowDays()
        local openFlag = defenceEnemyVoApi:getAcOpenFlag()
        if acDays == defenceEnemyVoApi:getFightDayCfg() then -- 活动日当天
            if openFlag == 0 and (base.serverTime < openSt or base.serverTime > openEt) then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("rebelReactor_lb16", {defenceEnemyVoApi:getConfig("fightTime")[1], defenceEnemyVoApi:getConfig("fightTime")[2]}),30)
                do return end
            end
        else
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("rebelReactor_lb32"),30)
            do return end
        end

        -- 二次提示
        local function sureHandler()
            local function callBackFunc()
                if self:checkCanRefresh() == true then
                    if closeCallBack then
                        closeCallBack()
                    end
                    self:close()
                end
            end
            defenceEnemyVoApi:openEnemyDefence(callBackFunc)
        end
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sureHandler,getlocal("dialog_title_prompt"),getlocal("rebelReactor_lb17"),nil,layerNum+1)
    end
    local menuItem=GetButtonItem("ac_common_btn17.png","ac_common_btn18.png","ac_common_btn18.png",touchItem,1000,btnStr,G_getLS(20, 18))
    menuItem:setEnabled(btnEnabled)
    local menu=CCMenu:createWithItem(menuItem)
    menu:setPosition(ccp(self.bgSize.width/2, 50))
    menu:setTouchPriority(-(self.layerNum-1)*20-7)
    dialogBg:addChild(menu,3)

    -- 按钮上的一行描述
    G_addWrapLb(dialogBg, ccp(self.bgSize.width/2, menu:getPositionY() + G_getH(menuItem)/2 + 5), getlocal("rebelReactor_lb15"), G_getLS(20,16), self.bgSize.width - 20, {anchorCcp=ccp(0.5, 0), childNum=1, lbType="center", fColor=ccc3(207,129,109)})
    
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

function defenceEnemyOpenConfirmSD:dispose()
    self.layerNum = nil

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