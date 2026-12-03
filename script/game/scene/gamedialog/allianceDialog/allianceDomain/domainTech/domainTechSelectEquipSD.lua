
-- 海域科技 选择装备
domainTechSelectEquipSD=smallDialog:new()
function domainTechSelectEquipSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.dialogWidth = 530
    nc.dialogHeight = 680

    return nc
end

function domainTechSelectEquipSD:dispose()

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil

end

function domainTechSelectEquipSD:init(layerNum,parent,slotIdx)

    self.layerNum=layerNum
    self.parent = parent
    self.slotIdx = slotIdx
        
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

    local function close()
        PlayEffect(audioCfg.mouseClick)
        self:close()
    end
    local closeBtnItem = GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",close,nil,nil,nil)
    closeBtnItem:setPosition(0,0)
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
           
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-7)
    self.closeBtn:setPosition(ccp(self.dialogWidth-closeBtnItem:getContentSize().width,self.dialogHeight-closeBtnItem:getContentSize().height))
    dialogBg:addChild(self.closeBtn)
    
    local titleLb=GetTTFLabel(getlocal("superEquip_select"),G_t4)
    titleLb:setColor(ccc3(183,247,255))
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-23))
    dialogBg:addChild(titleLb)

    local blackBg=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    blackBg:setContentSize(CCSize(self.dialogWidth-4,self.dialogHeight-60))
    blackBg:setAnchorPoint(ccp(0.5,1))
    blackBg:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-50))
    self.bgLayer:addChild(blackBg)

    local bgWidth = blackBg:getContentSize().width
    local bgHeight = blackBg:getContentSize().height

    local slotEquipKey = domainTechVoApi:getEquipSlotKey(slotIdx)
    local cellWidth = bgWidth
    local cellHeight = 170
    local dataList = domainTechVoApi:getCanUseEquipList()
    local cellNum = SizeOfTable(dataList)
    if cellNum>0 then
        local listTv
        -- 显示部队列表
        local function showTvCallBack(handler,fn,idx,cel)
            if fn=="numberOfCellsInTableView" then
                return cellNum
            elseif fn=="tableCellSizeForIndex" then
                return CCSizeMake(cellWidth,cellHeight)
            elseif fn=="tableCellAtIndex" then
                local cell=CCTableViewCell:new()
                cell:autorelease()

                local cellIdx = idx + 1
                local equipKey = dataList[cellIdx]
                local cellData = domainTechVoApi:getEquipCfg(equipKey)

                local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("common_cellBkg.png", CCRect(12, 12, 96, 96),function()end)
                backSprie:setContentSize(CCSizeMake(cellWidth-15,cellHeight-6))
                backSprie:setAnchorPoint(ccp(0.5,0.5))
                backSprie:setPosition(cellWidth/2,cellHeight/2)
                cell:addChild(backSprie)

                local iconSp = domainTechVoApi:getIconSp(equipKey,nil,true)
                iconSp:setAnchorPoint(ccp(0,1))
                iconSp:setPosition(15,backSprie:getContentSize().height-15)
                backSprie:addChild(iconSp)

                local nameLb = GetTTFLabelWrap(domainTechVoApi:getTechNameStr(equipKey,domainTechVoApi:getEquipLv(equipKey)),G_getLS(20,16),CCSizeMake(400,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                nameLb:setAnchorPoint(ccp(0,1))
                nameLb:setPosition(iconSp:getPositionX()+iconSp:getContentSize().width+10,iconSp:getPositionY())
                backSprie:addChild(nameLb)

                local attPosX, attPosY = nameLb:getPositionX(),iconSp:getPositionY()-iconSp:getContentSize().height/2
                for k,v in pairs(cellData.attType) do
                    local attNameLb = GetTTFLabel(getlocal("superEquip_attUp_"..v),G_getLS(20,16))
                    attNameLb:setAnchorPoint(ccp(0,0.5))
                    attNameLb:setPosition(attPosX,attPosY)
                    attNameLb:setColor(G_subTitleColor)
                    backSprie:addChild(attNameLb)

                    local attValueLb = GetTTFLabel(redEquipVoApi:getEffectValueStr(v,cellData.param[k]),G_getLS(20,16))
                    attValueLb:setAnchorPoint(ccp(0,0.5))
                    attValueLb:setPosition(attNameLb:getPositionX()+attNameLb:getContentSize().width+5,attNameLb:getPositionY())
                    backSprie:addChild(attValueLb)

                    attPosX = attValueLb:getPositionX() + attValueLb:getContentSize().width + G_getLS(60,30) 
                end

                local equipPointLb = GetTTFLabelWrap(getlocal("domainTech_equip_point",{cellData.equipPoints}),G_getLS(20,16),CCSizeMake(nameLb:getContentSize().width,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
                equipPointLb:setAnchorPoint(ccp(0,0))
                equipPointLb:setPosition(iconSp:getPositionX()+iconSp:getContentSize().width+10,iconSp:getPositionY()-iconSp:getContentSize().height)
                backSprie:addChild(equipPointLb)

                local skillNameLb = GetTTFLabelWrap(domainTechVoApi:getTechNameStr(cellData.unlockSkill[1],cellData.unlockSkill[2]),G_getLS(20,16),CCSizeMake(nameLb:getContentSize().width,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                skillNameLb:setAnchorPoint(ccp(0,1))
                skillNameLb:setPosition(iconSp:getPositionX(),iconSp:getPositionY()-iconSp:getContentSize().height-10)
                backSprie:addChild(skillNameLb)

                local btnPic1,btnPic2 = "eliteShip_goldBtn.png","eliteShip_goldBtnDown.png"
                local btnStr = getlocal("mergeShop_superequip")
                local btnClick = true
                local btnFlag = 1
                local eqiupPos = domainTechVoApi:getSlotIdxOfEquipKey(equipKey)
                if G_checkIsSameString(slotEquipKey,equipKey)==true then
                    btnPic1,btnPic2 = "dailyTask3_btn.png","dailyTask3_btnDown.png"
                    btnStr = getlocal("accessory_unware")
                    btnFlag = 2
                elseif eqiupPos~=nil then
                    btnStr = getlocal("alien_tech_used_status_1")
                    btnClick = false
                end

                local function attackHandler()
                    if self and listTv and listTv:getScrollEnable()==true and listTv:getIsScrolled()==false then
                        if G_checkClickEnable()==false then
                            do return end
                        else
                            base.setWaitTime=G_getCurDeviceMillTime()
                        end
                        PlayEffect(audioCfg.mouseClick)
                        local function requestCallBack(fn,data)
                            local ret,sData=base:checkServerData(data)
                            if ret==true then
                                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_successfulOperation"),28)
                                if parent and parent.refreshContent then
                                    parent:refreshContent()
                                end
                                self:close()
                            end
                        end
                        if btnFlag==1 then -- 装备
                            socketHelper:domainTechPersonEquip(requestCallBack,equipKey,slotIdx)
                        else 
                            -- 卸下
                            socketHelper:domainTechPersonTakeOff(requestCallBack,slotIdx)
                        end
                    end
                end
                local attackItem=GetButtonItem(btnPic1,btnPic2,btnPic2,attackHandler,nil,btnStr,G_getLS(22,16))
                attackItem:setAnchorPoint(ccp(1,0))
                attackItem:setPosition(backSprie:getContentSize().width-iconSp:getPositionX(),15)
                attackItem:setEnabled(btnClick)

                local function showSkillDescHandler()
                    if self and listTv and listTv:getScrollEnable()==true and listTv:getIsScrolled()==false then
                        if G_checkClickEnable()==false then
                            do return end
                        else
                            base.setWaitTime=G_getCurDeviceMillTime()
                        end
                        PlayEffect(audioCfg.mouseClick)
                        local tabStr={"\n",domainTechVoApi:getTechDescStr(cellData.unlockSkill[1],cellData.unlockSkill[2]<=0 and domainTechVoApi:getSkillShowLv(equipKey) or cellData.unlockSkill[2]),"\n"}
                        local td=smallDialog:new()
                        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,23,nil)
                        sceneGame:addChild(dialog,self.layerNum+1)
                    end
                end

                local infoItem = GetButtonItem("eliteShip_info1.png","eliteShip_info2.png","eliteShip_info2.png",showSkillDescHandler)
                infoItem:setAnchorPoint(ccp(1,1))
                infoItem:setPosition(attackItem:getPositionX(),iconSp:getPositionY())

                local btnMenu=CCMenu:createWithItem(attackItem)
                btnMenu:addChild(infoItem)
                btnMenu:setTouchPriority(-(self.layerNum-1)*20-3)
                btnMenu:setPosition(ccp(0,0))
                backSprie:addChild(btnMenu)
                
                return cell
            elseif fn=="ccTouchBegan" then
                return true
            elseif fn=="ccTouchMoved" then
            elseif fn=="ccTouchEnded"  then
            end
        end
        local hd1= LuaEventHandler:createHandler(showTvCallBack)
        listTv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(cellWidth,bgHeight-10),nil)
        listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
        listTv:setPosition(0,5)
        listTv:setMaxDisToBottomOrTop(50)
        blackBg:addChild(listTv)
    else
        local noCellLb=GetTTFLabelWrap(getlocal("domainTech_noCanEquip"),G_t4,CCSizeMake(bgWidth-100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        noCellLb:setPosition(bgWidth/2,bgHeight/2)
        blackBg:addChild(noCellLb,2)
    end

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),close)
    touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)

    sceneGame:addChild(self.dialogLayer,self.layerNum)
    self.dialogLayer:setPosition(ccp(0,0))

end


