
-- 红色装备 升星界面
superEquipRiseStarDialog = commonDialog:new()

function superEquipRiseStarDialog:new(equipId)
    local nc = {}
    setmetatable(nc, self)
    self.__index = self

    nc.equipId = equipId
    nc.riseFlag = false

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    spriteController:addPlist("public/aliencampsite2.plist")
    spriteController:addTexture("public/aliencampsite2.png")

    spriteController:addPlist("public/redEquip/redEquipImage.plist")
    spriteController:addTexture("public/redEquip/redEquipImage.png")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

    spriteController:addPlist("public/alienTech/alien_tech_image_1.plist")
    spriteController:addTexture("public/alienTech/alien_tech_image_1.pvr.ccz")

    return nc
end

function superEquipRiseStarDialog:doUserHandler()
    self.panelLineBg:setVisible(false)

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local topBg = CCSprite:create("public/redEquip/redEquip_riseBg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    topBg:setAnchorPoint(ccp(0.5,1))
    topBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-85)
    self.bgLayer:addChild(topBg)

    local function showInfoHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local strTb = {getlocal("redEquip_riseStar_info1"),getlocal("redEquip_riseStar_info2"),}
        tipShowSmallDialog:showStrInfo(self.layerNum+1,true,true,nil,getlocal("ladder_help_subtitle_1_2"),strTb,nil,23)
    end
    local infoItem = GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",showInfoHandler)
    infoItem:setAnchorPoint(ccp(0.5,0.5))
    infoItem:setPosition(G_VisibleSizeWidth-80,G_VisibleSizeHeight-140)

    local infoMenu = CCMenu:createWithItem(infoItem)
    infoMenu:setPosition(0,0)
    infoMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    self.bgLayer:addChild(infoMenu,2)

    self:initContent()
end

function superEquipRiseStarDialog:initContent()

    if self.contentBg~=nil then
        self.contentBg:removeFromParentAndCleanup(true)
        self.contentBg = nil
    end

    self.contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    self.contentBg:setContentSize(CCSize(G_VisibleSizeWidth,G_VisibleSizeHeight))
    self.contentBg:setAnchorPoint(ccp(0.5,0.5))
    self.contentBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2)
    self.contentBg:setOpacity(0)
    self.bgLayer:addChild(self.contentBg)

    local posY = G_VisibleSizeHeight-110
    local diffY = 20
    local equipCfg = superEquipVoApi:getEquipCfgById(self.equipId)
    local equipVo = redEquipVoApi:getEquipDataById(self.equipId)


    local equipIcon = superEquipVoApi:getEquipIcon(self.equipId,nil,nil,nil,equipCfg.qiangdu or 0,nil,nil,nil,equipVo)
    equipIcon:setAnchorPoint(ccp(0.5,1))
    equipIcon:setPosition(G_VisibleSizeWidth/2,posY)
    self.contentBg:addChild(equipIcon)

    posY = posY - equipIcon:getContentSize().height - diffY

    local nowStar,nowStep = redEquipVoApi:getRiseStarAndStep(equipVo.riseStar,equipVo.key)
    local riseStarLb = GetTTFLabelWrap(getlocal("redEquip_riseStep",{nowStar,nowStep}),G_t4,CCSizeMake(G_VisibleSizeWidth-60,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    riseStarLb:setAnchorPoint(ccp(0.5,1))
    riseStarLb:setPosition(G_VisibleSizeWidth/2,posY)
    self.contentBg:addChild(riseStarLb)

    posY = posY - riseStarLb:getContentSize().height - diffY

    local starPosXTb = G_getIconSequencePosx(2,70,G_VisibleSizeWidth/2,equipCfg.starNum)
    redEquipVoApi:addRiseStarIcon(self.contentBg,equipVo,nil,starPosXTb,posY)

    self:showRiseStarAction(nowStar,nowStep,starPosXTb,posY,equipCfg.starNum,equipCfg.stepNum)

    posY = posY - 60 - diffY

    local infoBg = LuaCCScale9Sprite:createWithSpriteFrameName("aliencampsite_titleBkg_v2.png",CCRect(181,31,1,1),function()end)
    infoBg:setContentSize(CCSize(G_VisibleSizeWidth-50,posY-300))
    infoBg:setAnchorPoint(ccp(0.5,1))
    infoBg:setPosition(G_VisibleSizeWidth/2,posY)
    self.contentBg:addChild(infoBg)

    posY = posY - infoBg:getContentSize().height - diffY

    local tvHeight = infoBg:getContentSize().height-30
    local attTb = superEquipVoApi:getEquipAttUpForShow(equipCfg.attUp or {})
    local oldAttUp = superEquipVoApi:getEquipAttUpForShow(equipCfg.oldAttUp or {})
    local attNum = SizeOfTable(attTb)
    local skillTb = equipCfg.skill
    local cellWidth = infoBg:getContentSize().width-40
    local infoDiffY = 15
    local cellHeight = 20 + 30 + infoDiffY + (attNum<=0 and 100 or (50*math.ceil(attNum/2))) + 7 + infoDiffY + 30 + infoDiffY + 280 + infoDiffY
    if cellHeight<tvHeight then
        cellHeight = tvHeight
    end
    local infoPosY = cellHeight - 20
    local attNameWidth = G_getLS(90,130)
    local riseStarMax = redEquipVoApi:checkRiseStarMax(self.equipId)
    local listTv
    -- 显示部队列表
    local function showTvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return 1
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(cellWidth,cellHeight)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local attupTitleLb = GetTTFLabelWrap(getlocal("superEquip_infoAttup"),G_t10,CCSizeMake(cellWidth-60,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
            attupTitleLb:setAnchorPoint(ccp(0.5,1))
            attupTitleLb:setPosition(cellWidth/2,infoPosY)
            cell:addChild(attupTitleLb)

            infoPosY = infoPosY - attupTitleLb:getContentSize().height - infoDiffY
            
            if attNum>0 then
                for kk, vv in pairs(attTb) do
                    local attNameLb = GetTTFLabelWrap(getlocal("superEquip_attUp_"..vv[1])..":",G_getLS(22,16),CCSizeMake(attNameWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                    attNameLb:setAnchorPoint(ccp(0,1))
                    attNameLb:setPosition((kk-1)%2*cellWidth/2,infoPosY)
                    attNameLb:setColor(G_subTitleColor)
                    cell:addChild(attNameLb)
                    
                    local attLbAdd = GetTTFLabel(redEquipVoApi:getEffectValueStr(vv[1],vv[2]), G_getLS(22,16))
                    attLbAdd:setAnchorPoint(ccp(0, 0.5))
                    attLbAdd:setPosition(attNameLb:getPositionX() + attNameLb:getContentSize().width, attNameLb:getPositionY()-attNameLb:getContentSize().height/2)
                    cell:addChild(attLbAdd)

                    if oldAttUp[kk] and riseStarMax==false then
                        local riseStarUp = 1 + redEquipVoApi:getAttUpByRiseStar(equipVo.key,equipVo.riseStar+1)
                        if oldAttUp[kk][1]=="troopsAdd" then -- 带兵量衰减
                            riseStarUp = 1 + redEquipVoApi:getAttUpByRiseStar(equipVo.key,equipVo.riseStar+1)*redEquipCfg.main.addWeaken
                        end
                        local attLbAddNew = GetTTFLabel("("..redEquipVoApi:getEffectValueStr(oldAttUp[kk][1],redEquipVoApi:formatEffectValue(oldAttUp[kk][1],oldAttUp[kk][2]*riseStarUp),true)..")", G_getLS(22,16))
                        attLbAddNew:setAnchorPoint(ccp(0, 0.5))
                        attLbAddNew:setPosition(attLbAdd:getPositionX() + attLbAdd:getContentSize().width + 5, attLbAdd:getPositionY())
                        attLbAddNew:setColor(G_ColorEquipGreen)
                        cell:addChild(attLbAddNew)
                    end
                    
                    if kk%2==0 or kk==attNum then
                        infoPosY = infoPosY - 50
                    end
                end
            else
                local tipLb1 = GetTTFLabelWrap(getlocal("superEquip_noAttTip1"),G_getLS(22,18),CCSizeMake(cellWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                tipLb1:setAnchorPoint(ccp(0,1))
                tipLb1:setPosition(0,infoPosY)
                cell:addChild(tipLb1)

                infoPosY = infoPosY - tipLb1:getContentSize().height - infoDiffY

                local tipLb2 = GetTTFLabelWrap(getlocal("superEquip_noAttTip2"),G_getLS(22,18),CCSizeMake(cellWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                tipLb2:setAnchorPoint(ccp(0,1))
                tipLb2:setPosition(0,infoPosY)
                cell:addChild(tipLb2)

                infoPosY = infoPosY - tipLb2:getContentSize().height - infoDiffY
            end

            local line2 = CCSprite:createWithSpriteFrameName("superEquip_upgrade_line.png")
            line2:setScaleX(cellWidth/line2:getContentSize().width)
            line2:setAnchorPoint(ccp(0.5, 1))
            line2:setPosition(cellWidth/2, infoPosY)
            cell:addChild(line2)

            infoPosY = infoPosY - line2:getContentSize().height - infoDiffY
            
            local skillTitleLb = GetTTFLabelWrap(getlocal("superEquip_infoSkill"),G_t10,CCSizeMake(cellWidth-60,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
            skillTitleLb:setAnchorPoint(ccp(0.5, 1))
            skillTitleLb:setPosition(cellWidth/2, infoPosY)
            cell:addChild(skillTitleLb)

            infoPosY = infoPosY - skillTitleLb:getContentSize().height - infoDiffY

            local skillNameLb = GetTTFLabel(superEquipVoApi:getEquipSkillNameById(skillTb[1], skillTb[2])..":",G_getLS(22,16))
            skillNameLb:setAnchorPoint(ccp(0,1))
            skillNameLb:setPosition(0,infoPosY)
            skillNameLb:setColor(G_subTitleColor)
            cell:addChild(skillNameLb)

            local skillDescStr,skillValue = superEquipVoApi:getEquipSkillDesById(skillTb[1], skillTb[2])
            local skillDescLb = GetTTFLabelWrap(skillDescStr,G_getLS(22,16),CCSizeMake(cellWidth-10-skillNameLb:getContentSize().width,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            skillDescLb:setAnchorPoint(ccp(0,1))
            skillDescLb:setPosition(skillNameLb:getPositionX()+skillNameLb:getContentSize().width+5,infoPosY)
            cell:addChild(skillDescLb)

            infoPosY = infoPosY - skillDescLb:getContentSize().height - infoDiffY

            if riseStarMax==false then
                local nextSkillLv = equipCfg.oldSkillLv + redEquipVoApi:getSkillUpByRiseStar(equipVo.key,equipVo.riseStar+1)
                local skillNameNewLb = GetTTFLabel(superEquipVoApi:getEquipSkillNameById(skillTb[1], nextSkillLv)..":",G_getLS(22,16))
                skillNameNewLb:setAnchorPoint(ccp(0,1))
                skillNameNewLb:setPosition(0,infoPosY)
                skillNameNewLb:setColor(G_subTitleColor)
                cell:addChild(skillNameNewLb)

                local skillDescStrNew = superEquipVoApi:getEquipSkillDesById(skillTb[1], nextSkillLv)
                local skillDescNewLb = GetTTFLabelWrap(skillDescStrNew,G_getLS(22,16),CCSizeMake(cellWidth-10-skillNameLb:getContentSize().width,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                skillDescNewLb:setAnchorPoint(ccp(0,1))
                skillDescNewLb:setPosition(skillNameNewLb:getPositionX()+skillNameNewLb:getContentSize().width+5,infoPosY)
                cell:addChild(skillDescNewLb)
            end
            
            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded"  then
        end
    end
    local hd1= LuaEventHandler:createHandler(showTvCallBack)
    listTv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(cellWidth,tvHeight),nil)
    listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    listTv:setAnchorPoint(ccp(0,0))
    listTv:setPosition(ccp(20,5))
    listTv:setMaxDisToBottomOrTop(80)
    infoBg:addChild(listTv)

    local costFontLb = GetTTFLabelWrap(getlocal("alien_tech_consume_material"),G_t10,CCSizeMake(300,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    costFontLb:setAnchorPoint(ccp(0.5,1))
    costFontLb:setPosition(G_VisibleSizeWidth/2,posY)
    self.contentBg:addChild(costFontLb) 

    posY = posY - costFontLb:getContentSize().height - diffY

    local checkMaxLevel = redEquipVoApi:checkRiseStarMax(self.equipId)
    local propIconHeight = 80
    local useGems = 0
    local costProp = checkMaxLevel==true and {} or FormatItem(redEquipVoApi:getRiseStarCostProp(equipVo.riseStar+1,equipVo.key))
    local costPropNum = SizeOfTable(costProp)
    local resPosXTb = G_getIconSequencePosx(2,120,G_VisibleSizeWidth/2,costPropNum)

    if costPropNum<=0 then
        local noContentLb = GetTTFLabelWrap(getlocal("alliance_info_content"),G_t5,CCSizeMake(300,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        noContentLb:setAnchorPoint(ccp(0.5,0.5))
        noContentLb:setPosition(self.contentBg:getContentSize().width/2,posY-propIconHeight/2)
        self.contentBg:addChild(noContentLb) 
    end

    local costTmp = {}
    for k,v in pairs(costProp) do
        local hasNum = bagVoApi:getItemNumId(v.id)
        local costNum = v.num
        local iconSp = G_getItemIcon(v,propIconHeight,true,self.layerNum+1)
        iconSp:setAnchorPoint(ccp(0.5,1))
        iconSp:setPosition(resPosXTb[k],posY)
        iconSp:setTouchPriority(-(self.layerNum-1)*20-5)
        self.contentBg:addChild(iconSp)

        local numLb = GetTTFLabelWrap(FormatNumber(hasNum).."/"..FormatNumber(costNum),20,CCSizeMake(130,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
        numLb:setAnchorPoint(ccp(0.5,1))
        numLb:setPosition(iconSp:getPositionX(),iconSp:getPositionY()-propIconHeight-5)
        self.contentBg:addChild(numLb)

        if hasNum<costNum then
            numLb:setColor(G_ColorRedFlower)
            useGems = useGems + bagVoApi:getPropGemCost(v.key)*(costNum-hasNum)
            costTmp[v.key] = hasNum
        else
            costTmp[v.key] = costNum
        end
    end

    if checkMaxLevel==true then
        local maxLvLb = GetTTFLabelWrap(getlocal("alien_tech_level_max_title"),G_t4,CCSizeMake(G_VisibleSizeWidth-100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        maxLvLb:setAnchorPoint(ccp(0.5,0.5))
        maxLvLb:setPosition(G_VisibleSizeWidth/2,65)
        maxLvLb:setColor(G_notOwnedColor)
        self.contentBg:addChild(maxLvLb)
    else
        local function upgradeHandler()
            PlayEffect(audioCfg.mouseClick)
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            if self.isCloseing==true then
                do return end
            end
            if checkMaxLevel==true then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage30051"),28)
                do return end
            end
            local function upgradeCallBack(fn,data)
                local ret,sData = base:checkServerData(data)
                if ret==true then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_successfulOperation"),28)
                    for k,v in pairs(costTmp) do
                        bagVoApi:useItemNumId(tonumber(RemoveFirstChar(k)),v)
                    end
                    if useGems > 0 then
                        playerVoApi:setGems(playerVoApi:getGems() - useGems)
                    end
                    self:initContent()
                    self.riseFlag = true
                else
                    self.isCloseing = false
                end
            end
            local function confirm()
                self.isCloseing = true
                socketHelper:redEquipRiseStar(upgradeCallBack,self.equipId,useGems)
            end
            if useGems>0 then
                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirm,getlocal("dialog_title_prompt"),getlocal("seTechTree_no_prop",{useGems}),nil,self.layerNum+1)
            else
                confirm()
            end
        end
        local upgradeItem=GetButtonItem("BtnRecharge.png","BtnRecharge_Down.png","BtnRecharge_Down.png",upgradeHandler,nil,getlocal("redEquip_riseStar"),27)
        upgradeItem:setAnchorPoint(ccp(0.5,0.5))
        upgradeItem:setScale(0.85)
        upgradeItem:setPosition(ccp(G_VisibleSizeWidth/2,65))

        local btnMenu=CCMenu:createWithItem(upgradeItem)
        btnMenu:setTouchPriority(-(self.layerNum-1)*20-5)
        btnMenu:setPosition(ccp(0,0))
        self.contentBg:addChild(btnMenu)
    end
end

function superEquipRiseStarDialog:showRiseStarAction(star,step,starPosXTb,posY,maxStarNum,maxStepNum)
    if self.isCloseing==true and self.contentBg~=nil then
        local nowStar,nowStep = 0,0
        if step==0 then
            nowStar = star-1
            nowStep = maxStepNum-1
        else
            nowStar = star
            nowStep = step-1
        end
        local partSp = CCSprite:createWithSpriteFrameName("redEquip_riseAc10.png")
        partSp:setAnchorPoint(ccp(0.5,0.5))
        partSp:setPosition(starPosXTb[nowStar+1] or starPosXTb[maxStarNum],posY-30)
        partSp:setRotation((-71)*nowStep)
        local blendFunc = ccBlendFunc:new()
        blendFunc.src = GL_ONE
        blendFunc.dst = GL_ONE
        partSp:setBlendFunc(blendFunc)
        self.contentBg:addChild(partSp)

        local spcArr=CCArray:create()
        for kk=0,8 do
            local nameStr="redEquip_riseAc1"..kk..".png"
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            spcArr:addObject(frame)
        end
        local animation=CCAnimation:createWithSpriteFrames(spcArr)
        animation:setDelayPerUnit(0.07)
        local animate=CCAnimate:create(animation)
        if nowStep==(maxStepNum-1) then
            local fadeOut=CCFadeOut:create(0.01)
            local function circleAction()
                local circleSp = CCSprite:createWithSpriteFrameName("redEquip_riseAc20.png")
                circleSp:setAnchorPoint(ccp(0.5,0.5))
                circleSp:setPosition(starPosXTb[nowStar+1] or starPosXTb[maxStarNum],posY-30)
                circleSp:setOpacity(0)
                local blendFunc1 = ccBlendFunc:new()
                blendFunc1.src = GL_ONE
                blendFunc1.dst = GL_ONE
                circleSp:setBlendFunc(blendFunc1)
                self.contentBg:addChild(circleSp)
                    
                local spcArr1=CCArray:create()
                for kk=20,34 do
                    local nameStr="redEquip_riseAc"..kk..".png"
                    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                    spcArr1:addObject(frame)
                end
                local animation1=CCAnimation:createWithSpriteFrames(spcArr1)
                animation1:setDelayPerUnit(0.07)
                local animate1=CCAnimate:create(animation1)
                local fadeIn = CCFadeIn:create(0.1)
                local fadeOut1=CCFadeOut:create(0.2)
                local function remove()
                    if partSp then
                        partSp:removeFromParentAndCleanup(true)
                        partSp = nil
                    end
                    if circleSp then
                        circleSp:removeFromParentAndCleanup(true)
                        circleSp = nil
                    end
                    self.isCloseing = false
                end
                local removeFunc = CCCallFunc:create(remove)
                local acArr = CCArray:create()
                acArr:addObject(fadeIn)
                acArr:addObject(animate1)
                acArr:addObject(fadeOut1)
                acArr:addObject(removeFunc)
                local seq = CCSequence:create(acArr)
                circleSp:runAction(seq)
            end
            local circleActionFunc = CCCallFunc:create(circleAction)
            local acArr = CCArray:create()
            acArr:addObject(animate)
            acArr:addObject(fadeOut)
            acArr:addObject(circleActionFunc)
            local seq = CCSequence:create(acArr)
            partSp:runAction(seq)
        else
            local fadeOut=CCFadeOut:create(0.2)
            local function remove()
                if partSp then
                    partSp:removeFromParentAndCleanup(true)
                    partSp = nil
                end
                self.isCloseing = false
            end
            local removeFunc = CCCallFunc:create(remove)
            local acArr = CCArray:create()
            acArr:addObject(animate)
            acArr:addObject(fadeOut)
            acArr:addObject(removeFunc)
            local seq = CCSequence:create(acArr)
            partSp:runAction(seq)
        end
    end
end

function superEquipRiseStarDialog:showCompleted()
    G_hideAllCommonDialog(self)
end

function superEquipRiseStarDialog:dispose()
    
    G_displayAllCommonDialog()

	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer = nil
	end

    if self.riseFlag==true then
        eventDispatcher:dispatchEvent("superEquip.data.refresh",{0,0,0,0,0,1})
    end

	self = nil

	spriteController:removePlist("public/aliencampsite2.plist")
    spriteController:removeTexture("public/aliencampsite2.png")

    spriteController:removePlist("public/redEquip/redEquipImage.plist")
    spriteController:removeTexture("public/redEquip/redEquipImage.png")

    spriteController:removePlist("public/alienTech/alien_tech_image_1.plist")
    spriteController:removeTexture("public/alienTech/alien_tech_image_1.pvr.ccz")
    
end
