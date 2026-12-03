-- 异星宝石合成面板
alienStoneComposeSmallDialog=smallDialog:new()

function alienStoneComposeSmallDialog:new(operateType,stoneVo,wIdx)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.dialogHeight=450
    nc.dialogWidth=550

    return nc
end

function alienStoneComposeSmallDialog:init(layerNum)
	self.layerNum=layerNum
	local function nilFunc()
	end

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png",CCRect(134,100,2,1),nilFunc)
    dialogBg:setContentSize(CCSizeMake(self.dialogWidth,self.dialogHeight))
    dialogBg:setTouchPriority(-(self.layerNum-1)*20-2)
    self.bgLayer=dialogBg

    self.dialogLayer=CCLayer:create()
    self.dialogLayer:addChild(self.bgLayer,2)
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)
    self:show()
    local function close()
		PlayEffect(audioCfg.mouseClick)
        self:close()
	end
	local closeBtnItem = GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",close,nil,nil,nil)
	closeBtnItem:setPosition(0,0)
	closeBtnItem:setAnchorPoint(CCPointMake(0,0))
         
	self.closeBtn = CCMenu:createWithItem(closeBtnItem)
	self.closeBtn:setTouchPriority(-(layerNum-1)*20-5)
	self.closeBtn:setPosition(ccp(self.dialogWidth-closeBtnItem:getContentSize().width,self.dialogHeight-closeBtnItem:getContentSize().height))
	dialogBg:addChild(self.closeBtn)
    
    local titleLb=GetTTFLabel(getlocal("aw_stone_one_key_compose"),26)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-23))
    dialogBg:addChild(titleLb)
    titleLb:setColor(ccc3(183,247,255))

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),close)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)

    local selectBg =LuaCCScale9Sprite:createWithSpriteFrameName("aD_black.png",CCRect(9,9,2,2),function()end)
    selectBg:setContentSize(CCSizeMake(self.dialogWidth-4,self.dialogHeight-230))
    selectBg:ignoreAnchorPointForPosition(false)
    selectBg:setAnchorPoint(ccp(0.5,1))
    selectBg:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-60))
    dialogBg:addChild(selectBg)

    local btnLSize = 25
    if G_isLongLanguage()==true then
        btnLSize = 18
    end

    -- 选择的所有等级
    local selectTb = {}

    -- 需要消耗的道具
    local propId = alienStoneCfg.others.upItem
    propId = string.sub(propId,7,string.len(propId))

    local costNumLb = nil

    local function perfectHandler()
        if SizeOfTable(selectTb)<=0 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("aw_stone_wash_no_stone"),28)
            do return end
        end
        -- 需要道具数量
        local needPropNum,canComposeNum,canComposeNum9 = alienWeaponStoneVoApi:getPerfectComposeNeedPropNum(selectTb)
        if canComposeNum<=0 then
            if canComposeNum9>0 then
                smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("aw_stone_compose_bag_full_2"),nil,layerNum+1)
            else
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("aw_stone_compose_no_stone"),28)
            end
            do return end
        end
        local function requestOk(useProp,useGems)
            local function perfectCallBack(getStoneData)
                if useProp>0 then
                    bagVoApi:useItemNumId(tonumber(RemoveFirstChar(propId)),useProp)
                end
                if useGems>0 then
                    playerVoApi:setGems(playerVoApi:getGems()-useGems)
                end
                eventDispatcher:dispatchEvent("alienWeapon.stone.bagRefresh")
                if getStoneData then
                    local showStoneTb = {}
                    -- 成功的
                    if getStoneData.combresult then
                        table.insert(showStoneTb,getStoneData.combresult)
                    end
                    -- 失败的
                    if getStoneData.combfaild then
                        table.insert(showStoneTb,getStoneData.combfaild)
                    end
                    -- 检查十级宝石数量，是否需要上限提示
                    local isSelect9 = false
                    for k,v in pairs(selectTb) do
                        if v==9 then
                            isSelect9 = true
                            do break end
                        end
                    end
                    local showPrompt = false
                    if (alienWeaponStoneVoApi:getMaxLevelStoneNum()>=alienStoneCfg.others.tenLimit) and isSelect9==true then
                        showPrompt = true
                    end
                    alienWeaponStoneVoApi:showStoneComposeRewardSmallDialog(self.layerNum+1,showStoneTb,showPrompt)
                end
                self:close()
            end 
            alienWeaponStoneVoApi:requestComposeOneKey(perfectCallBack,2,selectTb,useProp,useGems)
        end
        local hasPropNum = bagVoApi:getItemNumId(tonumber(RemoveFirstChar(propId)))
        if hasPropNum<needPropNum then
            local diffNum = needPropNum-hasPropNum
            local needGems = diffNum*propCfg[propId].gemCost
            local function onConfirm()
                if playerVoApi:getGems()<needGems then
                    GemsNotEnoughDialog(nil,nil,needGems-playerVoApi:getGems(),self.layerNum+1,needGems)
                    self:close()
                else
                    requestOk(hasPropNum,needGems)
                end
            end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("aw_stone_compose_use_prompt",{needGems}),nil,self.layerNum+1)
        else
            requestOk(needPropNum,0)
        end
    end
    local btnScale = 0.75
    local perfectItem = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",perfectHandler,nil,getlocal("aw_stone_perfect_compose"),btnLSize)
    perfectItem:setPosition(ccp(self.dialogWidth/2-100,95))
    perfectItem:setScale(btnScale)

    local costCfg = propCfg[propId]
    if costCfg then
        local costPropSp = CCSprite:createWithSpriteFrameName(costCfg.icon)
        if costPropSp then
            costPropSp:setAnchorPoint(ccp(1,0.5))
            costPropSp:setPosition(ccp(perfectItem:getPositionX()-10,perfectItem:getPositionY()+perfectItem:getContentSize().height*btnScale/2+40/2))
            costPropSp:setScale(45/costPropSp:getContentSize().height)
            self.bgLayer:addChild(costPropSp)

            costNumLb = GetTTFLabelWrap("x0",23,CCSizeMake(60,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            costNumLb:setAnchorPoint(ccp(0,0.5))
            costNumLb:setPosition(ccp(costPropSp:getPositionX(),costPropSp:getPositionY()))
            self.bgLayer:addChild(costNumLb)
        end
    end

    local function composeHandler()
        if SizeOfTable(selectTb)<=0 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("aw_stone_wash_no_stone"),28)
            do return end
        end
        -- 需要道具数量
        local needPropNum,canComposeNum,canComposeNum9 = alienWeaponStoneVoApi:getPerfectComposeNeedPropNum(selectTb)
        if canComposeNum<=0 then
            if canComposeNum9>0 then
                smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("aw_stone_compose_bag_full_2"),nil,layerNum+1)
            else
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("aw_stone_compose_no_stone"),28)
            end
            do return end
        end
        local function composeCallBack(getStoneData)
            eventDispatcher:dispatchEvent("alienWeapon.stone.bagRefresh")
            eventDispatcher:dispatchEvent("alienWeapon.stone.refreshProp")
            if getStoneData then
                local showStoneTb = {}
                -- 成功的
                if getStoneData.combresult then
                    table.insert(showStoneTb,getStoneData.combresult)
                end
                -- 失败的
                if getStoneData.combfaild then
                    table.insert(showStoneTb,getStoneData.combfaild)
                end
                if showStoneTb[2]==nil then
                    showStoneTb[2] = {}
                end
                local reward
                -- 显示合成获得的道具
                if getStoneData.reward then
                    reward = FormatItem(getStoneData.reward)
                end
                -- 检查十级宝石数量，是否需要上限提示
                local isSelect9 = false
                for k,v in pairs(selectTb) do
                    if v==9 then
                        isSelect9 = true
                        do break end
                    end
                end
                local showPrompt = false
                if (alienWeaponStoneVoApi:getMaxLevelStoneNum()>=alienStoneCfg.others.tenLimit) and isSelect9==true then
                    showPrompt = true
                end
                alienWeaponStoneVoApi:showStoneComposeRewardSmallDialog(self.layerNum+1,showStoneTb,showPrompt,reward)
            end
            self:close()
        end 
        alienWeaponStoneVoApi:requestComposeOneKey(composeCallBack,1,selectTb,0,0)
    end
    local composeItem = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",composeHandler,nil,getlocal("alienWeapon_compose"),btnLSize)
    composeItem:setPosition(ccp(self.dialogWidth/2+100,95))
    composeItem:setScale(btnScale)

    local btnMenu = CCMenu:createWithItem(perfectItem)
    btnMenu:addChild(composeItem)
    btnMenu:setPosition(ccp(0,0))
    btnMenu:setTouchPriority(-(self.layerNum-1)*20-5)
    dialogBg:addChild(btnMenu)

    local checkFlag = {}
    local checkSpTb = {}
    local spWidth = 158
    local fontSize = 20
    if G_isLongLanguage()==true then
        fontSize = 16
    end
    for k=1,10 do

        local function checkHandler(object,fn,tag)
            local checkSp = checkSpTb[tag]
            if checkSp then
                local frame
                if checkFlag[tag]==true then
                    frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("alien_stone_check_bg.png")
                else
                    frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("alien_stone_check_flag.png")
                end
                if tag==10 then
                    if checkFlag[tag]==true then
                        checkFlag[tag] = nil
                        for kk=1,9 do
                            checkFlag[kk] = nil
                        end
                    else
                        checkFlag[tag] = true
                        for kk=1,9 do
                            checkFlag[kk] = true
                        end
                    end
                    for kk,vv in pairs(checkSpTb) do
                        if frame then
                            vv:setDisplayFrame(frame)
                        end
                    end
                else
                    if frame then
                        checkSp:setDisplayFrame(frame)
                    end
                    if checkFlag[tag]==true then
                        checkFlag[tag] = nil
                        if checkFlag[10]==true then
                            checkFlag[10]=nil
                            if frame then
                                checkSpTb[10]:setDisplayFrame(frame)
                            end
                        end
                    else
                        checkFlag[tag] = true
                    end
                end
                selectTb={}
                if checkFlag[10]==true then
                    selectTb = {1,2,3,4,5,6,7,8,9}
                else
                    for k,v in pairs(checkFlag) do
                        if v==true then
                            table.insert(selectTb,k)
                        end
                    end
                end
                local needPropNum = alienWeaponStoneVoApi:getPerfectComposeNeedPropNum(selectTb)
                if costNumLb then
                    costNumLb:setString("x"..needPropNum)
                    local hasPropNum = bagVoApi:getItemNumId(tonumber(RemoveFirstChar(propId)))
                    if hasPropNum<needPropNum then
                        costNumLb:setColor(G_ColorRedFlower)
                    else
                        costNumLb:setColor(G_ColorWhite)
                    end
                end
            end
        end
        local checkSp = LuaCCSprite:createWithSpriteFrameName("alien_stone_check_bg.png",checkHandler)
        checkSp:setAnchorPoint(ccp(0,0))
        checkSp:setPosition(25+((k-1)%3)*spWidth,composeItem:getPositionY()+composeItem:getContentSize().height*btnScale/2+60+math.floor((k-1)/3)*(checkSp:getContentSize().height+20))
        checkSp:setTag(k)
        checkSp:setTouchPriority(-(self.layerNum-1)*20-5)
        dialogBg:addChild(checkSp)
        checkSpTb[k] = checkSp

        local checkStr = getlocal("aw_stone_compose_check_name",{k})
        if k==10 then
            checkStr = getlocal("local_war_alliance_feat_all")
        end
        local checkLb = GetTTFLabelWrap(checkStr,fontSize,CCSizeMake(spWidth-checkSp:getContentSize().width,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        checkLb:setAnchorPoint(ccp(0,0.5))
        checkLb:setPosition(checkSp:getPositionX()+checkSp:getContentSize().width+5,checkSp:getPositionY()+checkSp:getContentSize().height/2)
        dialogBg:addChild(checkLb)
    end

    local descLb = GetTTFLabelWrap(getlocal("aw_stone_compose_onekey_desc"),fontSize,CCSizeMake(self.dialogWidth-50,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    descLb:setAnchorPoint(ccp(0.5,0.5))
    descLb:setPosition(self.dialogWidth/2,35)
    dialogBg:addChild(descLb)

    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
end

