-- 战争指挥部 技能详情
warDirectorSkillInfoSD=smallDialog:new()
function warDirectorSkillInfoSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.dialogWidth = 530
    nc.dialogHeight = 780

    return nc
end

function warDirectorSkillInfoSD:init(layerNum,parent,closeCallBack,skillKey)

    self.layerNum=layerNum
    self.parent = parent
    
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png",CCRect(134,100,2,1),function()end)
    dialogBg:setContentSize(CCSizeMake(self.dialogWidth,self.dialogHeight))
    dialogBg:setTouchPriority(-(self.layerNum-1)*20-2)
    self.bgLayer=dialogBg

    self.dialogLayer=CCLayer:create()
    self.dialogLayer:addChild(self.bgLayer,2)
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)
    self:show()

    self.skillKey = skillKey
    self.operateFlag = false -- 是否需要刷新数据

    local function close()
        PlayEffect(audioCfg.mouseClick)
        if closeCallBack and self.operateFlag==true then
            closeCallBack()
        end
        return self:close()
    end
    self.closeBtnItem = GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",close,nil,nil,nil)
    self.closeBtnItem:setPosition(0,0)
    self.closeBtnItem:setAnchorPoint(CCPointMake(0,0))
           
    self.closeBtn = CCMenu:createWithItem(self.closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-6)
    self.closeBtn:setPosition(ccp(self.dialogWidth-self.closeBtnItem:getContentSize().width,self.dialogHeight-self.closeBtnItem:getContentSize().height))
    dialogBg:addChild(self.closeBtn)

    local titleFontSize,titleFontColor = 26,ccc3(183,247,255)

    self.titleLb=GetTTFLabel(getlocal("playerInfo"),titleFontSize)
    self.titleLb:setColor(titleFontColor)
    self.titleLb:setAnchorPoint(ccp(0.5,0.5))
    self.titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-25))
    dialogBg:addChild(self.titleLb)

    self:refreshContent()

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),close)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)

    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
end

function warDirectorSkillInfoSD:parentRefresh()
    if self.parent and self.parent.refreshContent then
        self.parent:refreshContent()
    end
end


function warDirectorSkillInfoSD:refreshContent()

    local skillStatus = warDirectorVoApi:getSkillStatus(self.skillKey)
    if skillStatus~=1 and skillStatus~=2 then
        self.dialogHeight = 600
        self.bgLayer:setContentSize(CCSizeMake(self.dialogWidth,self.dialogHeight))
        
        if self.closeBtn then
            self.closeBtn:setPosition(ccp(self.dialogWidth-self.closeBtnItem:getContentSize().width,self.dialogHeight-self.closeBtnItem:getContentSize().height))
        end
        if self.titleLb then
            self.titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-25))
        end
    end

    if self.contentBg~=nil then
        self.contentBg:removeFromParentAndCleanup(true)
        self.contentBg = nil
    end
    self.contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(5,5,1,1),function()end)
    self.contentBg:setContentSize(CCSizeMake(self.dialogWidth,self.dialogHeight))
    self.contentBg:setPosition(getCenterPoint(self.bgLayer))
    self.contentBg:setOpacity(0)
    self.bgLayer:addChild(self.contentBg)

    local skillData = warDirectorVoApi:getSkillData(self.skillKey)

    local skillIconSp = nil
    if skillData==nil then
        skillIconSp = GraySprite:createWithSpriteFrameName(warDirectorVoApi:getSkillPicName(self.skillKey))
    else
        skillIconSp = CCSprite:createWithSpriteFrameName(warDirectorVoApi:getSkillPicName(self.skillKey))
    end
    skillIconSp:setAnchorPoint(ccp(0.5,1))
    skillIconSp:setPosition(85,self.dialogHeight-70)
    self.contentBg:addChild(skillIconSp)

    local fontSize = G_getLS(22,16)
    if G_isIOS()==false then
        fontSize = G_getLS(19,16)
    end

    local skillNameLb = GetTTFLabelWrap(warDirectorVoApi:getSkillName(self.skillKey),fontSize,CCSizeMake(275,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    skillNameLb:setAnchorPoint(ccp(0,1))
    skillNameLb:setPosition(skillIconSp:getPositionX()+skillIconSp:getContentSize().width/2+35,skillIconSp:getPositionY())
    skillNameLb:setColor(G_subTitleColor)
    self.contentBg:addChild(skillNameLb)

    if skillStatus>0 then -- 解锁之后才显示耐久与修理按钮

        local function showInfoHandler()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            local strTb = warDirectorVoApi:getBuildUnlockSkillLevel()
            tipShowSmallDialog:showStrInfo(self.layerNum+1,true,true,nil,getlocal("ladder_help_subtitle_1_2"),strTb,nil,23)
        end
        local infoItem = GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",showInfoHandler)
        infoItem:setAnchorPoint(ccp(1,1))
        infoItem:setPosition(self.dialogWidth-15,skillNameLb:getPositionY())
        infoItem:setScale(0.9)

        local durableLb = GetTTFLabelWrap(getlocal("warDirect_skillDurable",{warDirectorVoApi:getSkillDurable(self.skillKey).."%%"}),fontSize,CCSizeMake(130,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
        durableLb:setAnchorPoint(ccp(0.5,1))
        durableLb:setPosition(skillIconSp:getPositionX(),skillIconSp:getPositionY()-skillIconSp:getContentSize().height-3)
        self.contentBg:addChild(durableLb)

        local function repairHandler()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            if warDirectorVoApi:checkSkillCanRepair(self.skillKey)==false then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("warDirect_skillRepairPrompt"),30)
                do return end
            end
            local function closeCallBack()
                self.operateFlag = true
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_successfulOperation"),30)
                self:refreshContent()
            end
            warDirectorVoApi:showSkillRepairSmallDialog(self.layerNum+1,self,closeCallBack,self.skillKey)
        end
        local repairItem=GetButtonItem("aD_btn.png","aD_btnDown.png","aD_btnDown.png",repairHandler,nil,getlocal("fight_scene_repaire"),G_getLS(22,16))
        repairItem:setAnchorPoint(ccp(0.5,1))
        repairItem:setPosition(skillIconSp:getPositionX(),durableLb:getPositionY()-durableLb:getContentSize().height-10)
        repairItem:setEnabled(warDirectorVoApi:checkSkillCanRepair(self.skillKey))

        local btnMenu=CCMenu:createWithItem(repairItem)
        btnMenu:addChild(infoItem)
        btnMenu:setTouchPriority(-(self.layerNum-1)*20-3)
        btnMenu:setPosition(ccp(0,0))
        self.contentBg:addChild(btnMenu)
    end

    local posY = skillNameLb:getPositionY()-skillNameLb:getContentSize().height-10
    if skillStatus>0 then
        local equipIndex = warDirectorVoApi:getSkillEquipIdx(self.skillKey)
        if equipIndex==nil then
            equipIndex = getlocal("skill_equip_empty2")
        end
        local eqiupIdxLb = GetTTFLabelWrap(getlocal("warDirect_equipIdx",{equipIndex}),fontSize,CCSizeMake(275,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        eqiupIdxLb:setAnchorPoint(ccp(0,1))
        eqiupIdxLb:setPosition(skillNameLb:getPositionX(),posY)
        self.contentBg:addChild(eqiupIdxLb)

        posY = posY-eqiupIdxLb:getContentSize().height-10
    else
        local skillUnlockLb = GetTTFLabelWrap(getlocal("warDirect_skillUnlockPrompt",{warDirectorVoApi:getSkillUnlock(self.skillKey)}),fontSize,CCSizeMake(275,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        skillUnlockLb:setAnchorPoint(ccp(0,1))
        skillUnlockLb:setPosition(skillNameLb:getPositionX(),posY)
        skillUnlockLb:setColor(G_ColorRedFlower)
        self.contentBg:addChild(skillUnlockLb)

        posY = posY-skillUnlockLb:getContentSize().height-10
    end

    local skillLv = warDirectorVoApi:getSkillLevel(self.skillKey)
    local skillLvLb = GetTTFLabel(getlocal("world_war_level",{G_LV()..skillLv}),fontSize)
    skillLvLb:setAnchorPoint(ccp(0,1))
    skillLvLb:setPosition(skillNameLb:getPositionX(),posY)
    self.contentBg:addChild(skillLvLb)

    posY = posY-skillLvLb:getContentSize().height-10

    local skillPowerLb = GetTTFLabel(getlocal("alliance_boss_degree",{warDirectorVoApi:getSkillPower(self.skillKey)}),fontSize)
    skillPowerLb:setAnchorPoint(ccp(0,1))
    skillPowerLb:setPosition(skillNameLb:getPositionX(),skillLvLb:getPositionY()-skillLvLb:getContentSize().height-10)
    self.contentBg:addChild(skillPowerLb)

    if skillStatus==1 or skillStatus==2 then

        local skillLvLbNext = GetTTFLabel(" -> "..G_LV()..(skillLv+1),fontSize)
        skillLvLbNext:setAnchorPoint(ccp(0,0.5))
        skillLvLbNext:setPosition(skillLvLb:getPositionX()+skillLvLb:getContentSize().width,skillLvLb:getPositionY()-skillLvLb:getContentSize().height/2)
        self.contentBg:addChild(skillLvLbNext)
        skillLvLbNext:setColor(G_ColorEquipGreen)

        local skillPowerLbNext = GetTTFLabel("("..warDirectorVoApi:getSkillPower(self.skillKey,skillLv+1)..")",fontSize)
        skillPowerLbNext:setAnchorPoint(ccp(0,0.5))
        skillPowerLbNext:setPosition(skillPowerLb:getPositionX()+skillPowerLb:getContentSize().width+5,skillPowerLb:getPositionY()-skillPowerLb:getContentSize().height/2)
        self.contentBg:addChild(skillPowerLbNext)
        skillPowerLbNext:setColor(G_ColorEquipGreen)
    elseif skillStatus==3 then
        local skillLvLbMax = GetTTFLabel(" ("..getlocal("donatePointMax")..")",fontSize)
        skillLvLbMax:setAnchorPoint(ccp(0,0.5))
        skillLvLbMax:setPosition(skillLvLb:getPositionX()+skillLvLb:getContentSize().width,skillLvLb:getPositionY()-skillLvLb:getContentSize().height/2)
        self.contentBg:addChild(skillLvLbMax)
        skillLvLbMax:setColor(G_ColorRedFlower)
    end

    posY = posY-skillPowerLb:getContentSize().height-10

    local skillAttLb = GetTTFLabel(getlocal("warDirect_skillInfo_nextEffect"),fontSize)
    skillAttLb:setAnchorPoint(ccp(0,1))
    skillAttLb:setPosition(skillNameLb:getPositionX(),skillPowerLb:getPositionY()-skillPowerLb:getContentSize().height-10)
    skillAttLb:setColor(G_subTitleColor)
    self.contentBg:addChild(skillAttLb)

    posY = posY-skillAttLb:getContentSize().height-10

    local skillAttTb = warDirectorVoApi:getskillAddAtt(self.skillKey,skillLv)
    local nextLvAtt = nil
    if skillStatus==1 or skillStatus==2 then
        nextLvAtt = warDirectorVoApi:getskillAddAtt(self.skillKey,skillLv+1)
    end
    local attPosY = posY
    local skillCfg = warDirectorVoApi:getSkillCfg(self.skillKey)
    for k,v in pairs(skillAttTb) do
        local attNameLb = GetTTFLabel(getlocal("superEquip_attUp_"..v[1]),fontSize)
        attNameLb:setAnchorPoint(ccp(0,1))
        attNameLb:setPosition(skillAttLb:getPositionX(),attPosY)
        attNameLb:setColor(G_subTitleColor)
        self.contentBg:addChild(attNameLb)

        attPosY = attPosY - attNameLb:getContentSize().height - 10

        local attStr
        if skillCfg.upOrDown==1 then
            attStr = redEquipVoApi:getEffectValueStr(v[1],v[2])
        else
            attStr = "-"..redEquipVoApi:getEffectValueStr(v[1],v[2],true)
        end
        local attValueLb = GetTTFLabel(attStr,fontSize)
        attValueLb:setAnchorPoint(ccp(0,0.5))
        attValueLb:setPosition(attNameLb:getPositionX()+attNameLb:getContentSize().width+5,attNameLb:getPositionY()-attNameLb:getContentSize().height/2)
        self.contentBg:addChild(attValueLb)

        if nextLvAtt and nextLvAtt[k] then
            local attValueLbNext = GetTTFLabel("("..redEquipVoApi:getEffectValueStr(nextLvAtt[k][1],nextLvAtt[k][2],true)..")",fontSize)
            attValueLbNext:setAnchorPoint(ccp(0,0.5))
            attValueLbNext:setPosition(attValueLb:getPositionX()+attValueLb:getContentSize().width+5,attValueLb:getPositionY())
            attValueLbNext:setColor(G_ColorEquipGreen)
            self.contentBg:addChild(attValueLbNext)
        end
    end

    posY = attPosY-10

    local blackBg=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    blackBg:setAnchorPoint(ccp(0.5,1))
    local blackHeight = posY - 15
    if skillStatus>0 then
        blackHeight = posY - 90
    end
    blackBg:setContentSize(CCSize(self.dialogWidth-4,blackHeight))
    blackBg:setPosition(self.dialogWidth/2,posY)
    self.contentBg:addChild(blackBg)

    local titleBg = CCSprite:createWithSpriteFrameName("aD_bgLight.png")
    titleBg:setAnchorPoint(ccp(0.5,1))
    titleBg:setPosition(blackBg:getContentSize().width/2,blackBg:getContentSize().height-15)
    blackBg:addChild(titleBg)

    local titleLb=GetTTFLabel(getlocal("plane_skill_desc_title"),fontSize)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(titleBg:getContentSize().width/2,titleBg:getContentSize().height/2+5)
    titleLb:setColor(G_subTitleColor)
    titleBg:addChild(titleLb)

    local skillDescLb = GetTTFLabelWrap(warDirectorVoApi:getSkillDescStr(self.skillKey),fontSize-G_getLS(2,1),CCSizeMake(blackBg:getContentSize().width-50,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    skillDescLb:setAnchorPoint(ccp(0.5,1))
    skillDescLb:setPosition(titleBg:getPositionX(),titleBg:getPositionY()-titleBg:getContentSize().height-20)
    blackBg:addChild(skillDescLb)

    if skillStatus>0 then

        local function operateHandler()
            PlayEffect(audioCfg.mouseClick)
            local function callBack(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_successfulOperation"),30)
                    self:parentRefresh()
                    self:close()
                end
            end
            local equipIndex = warDirectorVoApi:getSkillEquipIdx(self.skillKey)
            if equipIndex~=nil then
                socketHelper:warDirectorSkillTakeOff(callBack,self.skillKey,equipIndex)
            else
                if warDirectorVoApi:checkHasCanEquipPos()==true then
                    socketHelper:warDirectorSkillEquip(callBack,self.skillKey)
                else
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("warDirect_skillEquipPosPrompt"),30)
                end
            end
        end
        local btnStr = getlocal("accessory_ware")
        if warDirectorVoApi:getSkillEquipIdx(self.skillKey)~=nil then
            btnStr = getlocal("accessory_unware")
        end
        local operateItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",operateHandler,nil,btnStr,26)
        operateItem:setAnchorPoint(ccp(0.5,0.5))
        operateItem:setScale(0.8)
        operateItem:setPosition(self.dialogWidth/2,-45)

        local btnMenu=CCMenu:createWithItem(operateItem)
        btnMenu:setTouchPriority(-(self.layerNum-1)*20-5)
        btnMenu:setPosition(ccp(0,0))
        blackBg:addChild(btnMenu,1)

        if skillStatus~=3 then

            local propTitleBg = CCSprite:createWithSpriteFrameName("aD_bgLight.png")
            propTitleBg:setAnchorPoint(ccp(0.5,1))
            propTitleBg:setPosition(blackBg:getContentSize().width/2,skillDescLb:getPositionY()-skillDescLb:getContentSize().height-30)
            blackBg:addChild(propTitleBg)

            local propTitleLb=GetTTFLabel(getlocal("tender_upgrade_need_prop"),fontSize)
            propTitleLb:setAnchorPoint(ccp(0.5,0.5))
            propTitleLb:setPosition(propTitleBg:getContentSize().width/2,propTitleBg:getContentSize().height/2+5)
            propTitleBg:addChild(propTitleLb)

            local canUpgrade = true
            -- 需要花费强化道具
            local costCfg = warDirectorVoApi:getSkillLevelUpCost(self.skillKey)
            local costTb = FormatItem(costCfg)
            local cellWidth,cellHeight = 125,160
            local cellNum = SizeOfTable(costTb)
            local listTv
            -- 显示部队列表
            local function showStoneTvCallBack(handler,fn,idx,cel)
                if fn=="numberOfCellsInTableView" then
                    return cellNum
                elseif fn=="tableCellSizeForIndex" then
                    return CCSizeMake(cellWidth,cellHeight)
                elseif fn=="tableCellAtIndex" then
                    local cell=CCTableViewCell:new()
                    cell:autorelease()

                    local function checkTvScroll()
                        if listTv and listTv:getScrollEnable()==true and listTv:getIsScrolled()==false then
                            return true
                        else
                            return false
                        end
                    end
                    local iconSp = G_getItemIcon(costTb[idx+1],100,true,self.layerNum+1,checkTvScroll,nil,nil,nil,nil,nil,100,20,true,true)
                    iconSp:setPosition(cellWidth/2,cellHeight/2+30)
                    iconSp:setTouchPriority(-(self.layerNum-1)*20-3)
                    cell:addChild(iconSp)

                    local hasNum = warDirectorVoApi:getPropNumFromBag(costTb[idx+1].key)
                    local numLb = GetTTFLabelWrap(FormatNumber(hasNum).."/"..FormatNumber(costTb[idx+1].num),fontSize,CCSizeMake(110,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
                    numLb:setAnchorPoint(ccp(0.5,1))
                    numLb:setPosition(iconSp:getPositionX(),iconSp:getPositionY()-50-8)
                    cell:addChild(numLb)

                    if hasNum<costTb[idx+1].num then
                        canUpgrade = false
                        numLb:setColor(G_ColorRedFlower)
                    else
                        numLb:setColor(G_ColorEquipGreen)
                    end

                    return cell
                elseif fn=="ccTouchBegan" then
                    return true
                elseif fn=="ccTouchMoved" then
                elseif fn=="ccTouchEnded"  then
                end
            end
            local hd1= LuaEventHandler:createHandler(showStoneTvCallBack)
            listTv=LuaCCTableView:createHorizontalWithEventHandler(hd1,CCSizeMake(blackBg:getContentSize().width-10,cellHeight),nil)
            listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
            listTv:setAnchorPoint(ccp(0,0))
            listTv:setPosition(5,propTitleBg:getPositionY()-propTitleBg:getContentSize().height-20-cellHeight)
            listTv:setMaxDisToBottomOrTop(80)
            blackBg:addChild(listTv)

            local function upgradeHandler()
                PlayEffect(audioCfg.mouseClick)
                if canUpgrade==false then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("noenough_prop1"),30)
                    do return end
                end
                if warDirectorVoApi:getSkillStatus(self.skillKey)==2 then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("warDirect_skillInfo_nextLevel",{warDirectorVoApi:getSkillLevelUnlock()}),30)
                    do return end
                end
                local function callBack(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true then
                        self.operateFlag = true
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_successfulOperation"),30)
                        self:refreshContent()
                    end
                end
                socketHelper:warDirectorSkillLevelUp(callBack,self.skillKey)
            end
            local upgradeItem=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",upgradeHandler,nil,getlocal("upgradeBuild"),26)
            upgradeItem:setAnchorPoint(ccp(0.5,0.5))
            upgradeItem:setScale(0.8)
            upgradeItem:setPosition(self.dialogWidth/4+25,-45)
            btnMenu:addChild(upgradeItem)

            operateItem:setPositionX(self.dialogWidth*3/4-25)
        end
    end
end

function warDirectorSkillInfoSD:tick()
end

function warDirectorSkillInfoSD:dispose()

    self.contentBg = nil
    self.closeBtnItem = nil
    self.closeBtn = nil
    self.titleLb = nil
    self = nil
end




