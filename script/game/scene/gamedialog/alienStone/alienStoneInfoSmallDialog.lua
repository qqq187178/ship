-- 异星宝石信息面板
alienStoneInfoSmallDialog=smallDialog:new()

function alienStoneInfoSmallDialog:new(operateType,stoneVo,wIdx)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.dialogHeight=450
    nc.dialogWidth=500

    nc.stoneVo = stoneVo -- 宝石数据
    nc.operateType = operateType+1 -- 操作类型 1=镶嵌 2=合成 3=洗练 4=卸下 5=取消合成 6=取消洗练
    nc.selectWIdx = wIdx -- 异星武器的位置
    return nc
end

function alienStoneInfoSmallDialog:init(layerNum)
	self.layerNum=layerNum
	local function nilFunc()
	end

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png",CCRect(134,100,2,1),nilFunc)
    dialogBg:setContentSize(CCSizeMake(self.dialogWidth,self.dialogHeight))
    dialogBg:setTouchPriority(-(layerNum-1)*20-2)
    self.bgLayer=dialogBg

    self.dialogLayer=CCLayer:create()
    self.dialogLayer:addChild(self.bgLayer,2)
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)
    self:show()
    local function close()
		PlayEffect(audioCfg.mouseClick)
		return self:close()
	end
	local closeBtnItem = GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",close,nil,nil,nil)
	closeBtnItem:setPosition(0,0)
	closeBtnItem:setAnchorPoint(CCPointMake(0,0))
         
	self.closeBtn = CCMenu:createWithItem(closeBtnItem)
	self.closeBtn:setTouchPriority(-(layerNum-1)*20-5)
	self.closeBtn:setPosition(ccp(self.dialogWidth-closeBtnItem:getContentSize().width,self.dialogHeight-closeBtnItem:getContentSize().height))
	dialogBg:addChild(self.closeBtn)
    
    local titleLb=GetTTFLabel(getlocal("aw_stone_info_title"),26)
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

    local selectBg =LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10,10,1,1),function()end)
    selectBg:setContentSize(CCSizeMake(self.dialogWidth-4,self.dialogHeight-160))
    selectBg:ignoreAnchorPointForPosition(false)
    selectBg:setAnchorPoint(ccp(0.5,1))
    selectBg:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-70))
    selectBg:setOpacity(180)
    dialogBg:addChild(selectBg)

    local stoneCfg = alienWeaponStoneVoApi:getStoneCfgById(self.stoneVo.id)

    local iconSp = alienWeaponStoneVoApi:getStoneIcon(function()end,self.stoneVo,true)
    iconSp:setPosition(ccp(70+iconSp:getContentSize().width/2,self.dialogWidth/2+40))
    dialogBg:addChild(iconSp,2)

    local iconBgSp = CCSprite:createWithSpriteFrameName("alien_stone_icon_bg.png")
    iconBgSp:setPosition(iconSp:getPosition())
    dialogBg:addChild(iconBgSp,1)

    local fontSize = 23
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
        fontSize = 20
    end

    local nameStr = alienWeaponStoneVoApi:getStoneNameStr(self.stoneVo.id)
    local nameLb = GetTTFLabelWrap(nameStr,fontSize,CCSizeMake(dialogBg:getContentSize().width/2+40,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    nameLb:setAnchorPoint(ccp(0,1))
    nameLb:setPosition(ccp(iconSp:getPositionX()+iconSp:getContentSize().width/2+15,iconSp:getPositionY()+iconSp:getContentSize().height/2))
    nameLb:setColor(G_alienStoneColorTb[stoneCfg.color] or G_ColorWhite)
    dialogBg:addChild(nameLb)

    local fitLb = GetTTFLabelWrap(getlocal("aw_stone_equip_fit",{alienStoneCfg.others.levelLimit[stoneCfg.level]}),fontSize,CCSizeMake(dialogBg:getContentSize().width/2+40,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
    fitLb:setAnchorPoint(ccp(0,0))
    fitLb:setPosition(ccp(nameLb:getPositionX(),iconSp:getPositionY()-iconSp:getContentSize().height/2+2))
    dialogBg:addChild(fitLb)

    local lineSp = CCSprite:createWithSpriteFrameName("battle_result_line.png")
    lineSp:setScale((self.dialogWidth-80)/lineSp:getContentSize().width)
    lineSp:setPosition(self.dialogWidth/2,iconSp:getPositionY()-iconSp:getContentSize().height/2-30)
    dialogBg:addChild(lineSp)

    local effectLb = GetTTFLabelWrap(getlocal("aw_stone_wash_effect_1")..alienWeaponStoneVoApi:getStoneEffectById(self.stoneVo.id),fontSize,CCSizeMake(dialogBg:getContentSize().width/2-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    effectLb:setAnchorPoint(ccp(0.5,0.5))
    effectLb:setPosition(ccp(self.dialogWidth/2,lineSp:getPositionY()-55))
    dialogBg:addChild(effectLb)

    if self.stoneVo.tid then

        effectLb:setPositionX(self.dialogWidth/4)

        local skillStr,color = alienWeaponStoneVoApi:getStoneSkillById(self.stoneVo.tid)
        local skillLb = GetTTFLabelWrap(getlocal("aw_stone_wash_effect_2")..skillStr,fontSize,CCSizeMake(dialogBg:getContentSize().width/2-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        skillLb:setAnchorPoint(ccp(0.5,0.5))
        skillLb:setPosition(ccp(self.dialogWidth*3/4,effectLb:getPositionY()))
        dialogBg:addChild(skillLb)

        color = G_AccessoryColorTb[color] or G_ColorWhite
        skillLb:setColor(color)
    end

    if self.operateType==1 or self.operateType==4 then
        local btnStr = ""
        if self.operateType==1 then
            btnStr = getlocal("aw_stone_equip")
        elseif self.operateType==2 then
            btnStr = getlocal("dailyAnswer_tab1_btn")
        elseif self.operateType==3 then
            btnStr = getlocal("dailyAnswer_tab1_btn")
        elseif self.operateType==4 then
            btnStr = getlocal("accessory_unware")
        elseif self.operateType==5 then
            btnStr = getlocal("cancel")
        elseif self.operateType==6 then
            btnStr = getlocal("cancel")
        end

        local function operateHandler()
            if self.operateType==1 then -- 镶嵌
                local stoneColor = stoneCfg.color
                local wID = alienWeaponVoApi:getWeaponWearForShow(self.selectWIdx)
                if wID and wID~=0 then
                    local weaponVo = alienWeaponVoApi:getWeaponVoById(wID)
                    local stoneLv = stoneCfg.level
                    local fitCfg = alienStoneCfg.fit[wID].color
                    local fitFlag = false
                    for k,v in pairs(fitCfg) do
                        if stoneColor==v then
                            fitFlag = true
                            do break end
                        end
                    end
                    if fitFlag==false then
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("aw_stone_equip_color_error"),28)
                        do return end
                    end
                    local slotUnLock,unLockLv = alienWeaponStoneVoApi:checkSlotUnLock(wID,stoneColor)
                    if slotUnLock==false then
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("aw_stone_equip_color_lock",{getlocal("stone_name_color_"..stoneColor),unLockLv}),28)
                        do return end
                    end
                    local lvOk,needWeaponLv = alienWeaponStoneVoApi:checkStoneLvOk(weaponVo.lv,stoneLv)
                    -- 宝石等级对应武器等级
                    if lvOk==false then
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("aw_stone_equip_too_high",{stoneLv,needWeaponLv}),28)
                        do return end
                    end
                    local function requestCallBack()
                        eventDispatcher:dispatchEvent("alienWeapon.stone.equip",{tag=self.selectWIdx})
                        eventDispatcher:dispatchEvent("alienWeapon.stone.bagRefresh")
                        self:close()
                    end
                    alienWeaponStoneVoApi:requestEquipStone(requestCallBack,1,wID,self.stoneVo.tid or self.stoneVo.id)
                else
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("aw_stone_no_weapon"),28)
                end
            elseif self.operateType==2 then -- 合成
                if self.stoneVo.tid then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("aw_stone_compose_max_lv"),28)
                    do return end
                end
                if self.stoneVo.num<2 then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("aw_stone_compose_num_error"),28)
                    do return end
                end
                eventDispatcher:dispatchEvent("alienWeapon.stone.compose",self.stoneVo)
                self:close()
            elseif self.operateType==3 then -- 洗练
                if self.stoneVo.tid==nil then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("aw_stone_wash_need_lv"),28)
                    do return end
                end
                eventDispatcher:dispatchEvent("alienWeapon.stone.wash",self.stoneVo)
                self:close()
            elseif self.operateType==4 then -- 卸下
                local function requestCallBack()
                    eventDispatcher:dispatchEvent("alienWeapon.stone.equip",{tag=self.selectWIdx})
                    eventDispatcher:dispatchEvent("alienWeapon.stone.bagRefresh")
                    self:close()
                end
                local wID = alienWeaponVoApi:getWeaponWearForShow(self.selectWIdx)
                alienWeaponStoneVoApi:requestEquipStone(requestCallBack,2,wID,self.stoneVo.tid or self.stoneVo.id)
            elseif self.operateType==5 or self.operateType==6 then -- 取消选中
                if self.operateType==5 then
                    eventDispatcher:dispatchEvent("alienWeapon.stone.compose")
                else
                    eventDispatcher:dispatchEvent("alienWeapon.stone.wash")
                end
                self:close()
            end
        end
        local picName = "BtnCancleSmall.png"
        local picNameDown = "BtnCancleSmall_Down.png"
        if self.operateType>3 then
            picName = "BtnRechargeSmall.png"
            picNameDown = "BtnRechargeSmall_Down.png"
        end
        local operateItem = GetButtonItem(picName,picNameDown,picNameDown,operateHandler,nil,btnStr,25)
        operateItem:setScale(0.75)
        operateItem:setPosition(ccp(self.dialogWidth/2,45))

        local btnMenu = CCMenu:createWithItem(operateItem)
        btnMenu:setPosition(ccp(0,0))
        btnMenu:setTouchPriority(-(layerNum-1)*20-5)
        dialogBg:addChild(btnMenu)
    end

    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
end

