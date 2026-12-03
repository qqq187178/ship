-- 精英战舰 选择精锐技能界面并装备
eliteShipSelectSkillSD = smallDialog:new()
function eliteShipSelectSkillSD:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.dialogWidth = 530
    nc.dialogHeight = 670

    return nc
end

function eliteShipSelectSkillSD:init(layerNum,closeCallBack,fleetGroup)
    self.layerNum = layerNum
    
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png", CCRect(134, 100, 2, 1), function()end)
    dialogBg:setContentSize(CCSizeMake(self.dialogWidth, self.dialogHeight))
    dialogBg:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    self.bgLayer = dialogBg
    
    self.dialogLayer = CCLayer:create()
    self.dialogLayer:addChild(self.bgLayer, 2)
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    self.dialogLayer:setBSwallowsTouches(true)
    self:show()
    
    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    local closeBtnItem = GetButtonItem("aD_close.png", "aD_closeDown.png", "aD_closeDown.png", close, nil, nil, nil)
    closeBtnItem:setPosition(self.dialogWidth - closeBtnItem:getContentSize().width, self.dialogHeight - closeBtnItem:getContentSize().height+2)
    closeBtnItem:setAnchorPoint(CCPointMake(0, 0))
    
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum - 1) * 20 - 7)
    closeBtn:setPosition(0,0)
    dialogBg:addChild(closeBtn)
    
    local titleLb = GetTTFLabel(getlocal("skill_select"), G_getLS(22,18))
    titleLb:setColor(ccc3(183, 247, 255))
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    titleLb:setPosition(ccp(self.dialogWidth / 2, self.dialogHeight - 23))
    dialogBg:addChild(titleLb)

    local contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png", CCRect(9, 9, 2, 2), function()end)
    contentBg:setAnchorPoint(ccp(0.5,1))
    contentBg:setContentSize(CCSize(self.dialogWidth - 4,self.dialogHeight - 60 - 95))
    contentBg:setPosition(self.dialogWidth / 2, self.dialogHeight-60)
    dialogBg:addChild(contentBg)

    local okBtnLbRefreshHandler = nil -- 刷新按钮文字的方法

    local skillList = eliteShipVoApi:getUnlockSkill()
    local skillNum = #skillList
    local selectIdx = eliteShipVoApi:getGroupEquipSkillKeyIndex(fleetGroup,skillList)
    if skillNum>0 then
        local rowNum = 2
        local cellNum = math.ceil(skillNum/rowNum)
        local cellWidth = contentBg:getContentSize().width
        local cellHeight = 235
        local posXTb = G_getIconSequencePosx(2,cellWidth/rowNum,cellWidth/2,rowNum)
        local tableView = nil
        local selectSpTb = {}
        if selectIdx==nil then 
            selectIdx = 1
        end
        local function showInfoHandler(tag)
            if tableView then
                if tableView:getScrollEnable()==true and tableView:getIsScrolled()==false then
                    PlayEffect(audioCfg.mouseClick)
                    local skillIdx = tag - 100
                    eliteShipVoApi:showSkillInfoSmallDialog(self.layerNum+1,skillList[skillIdx],fleetGroup)
                end
            end
        end

        local function clickSkillHandler(p1,p2,tag)
            if tableView then
                if tableView:getScrollEnable()==true and tableView:getIsScrolled()==false then
                    PlayEffect(audioCfg.mouseClick)
                    local skillIdx = tag - 100
                    if selectIdx~=skillIdx then
                        if selectSpTb[skillIdx] then
                            selectSpTb[skillIdx]:setVisible(true)
                        end
                        if selectSpTb[selectIdx] then
                            selectSpTb[selectIdx]:setVisible(false)
                        end
                        selectIdx = skillIdx
                        if okBtnLbRefreshHandler then
                            okBtnLbRefreshHandler()
                        end
                    end
                end
            end
        end
        local function tvCallBack(handler,fn,idx,cel)
            if fn=="numberOfCellsInTableView" then
                return cellNum
            elseif fn=="tableCellSizeForIndex" then
                return CCSizeMake(cellWidth,cellHeight)
            elseif fn=="tableCellAtIndex" then
                local cell=CCTableViewCell:new()
                cell:autorelease()

                for index=1,rowNum do

                    local cellIdx = idx*rowNum + index
                    local skillKey = skillList[cellIdx]
                    if skillKey then

                        local cellBg = LuaCCSprite:createWithSpriteFrameName("eliteShip_skillBg.jpg", clickSkillHandler)
                        cellBg:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
                        cellBg:setAnchorPoint(ccp(0.5, 0.5))
                        cellBg:setPosition(posXTb[index],cellHeight/2)
                        cellBg:setTag(100+cellIdx)
                        cell:addChild(cellBg)

                        local bgWidth = cellBg:getContentSize().width
                        local bgHeight = cellBg:getContentSize().height

                        local selectBorderSp = LuaCCScale9Sprite:createWithSpriteFrameName("eliteShip_select.png",CCRect(44,44,2,2),function()end) 
                        selectBorderSp:setContentSize(CCSizeMake(bgWidth+30,bgHeight+30))
                        selectBorderSp:setPosition(getCenterPoint(cellBg))
                        if selectIdx~=cellIdx then
                            selectBorderSp:setVisible(false)
                        end
                        cellBg:addChild(selectBorderSp,3)
                        selectSpTb[cellIdx] = selectBorderSp

                        local equipType,equipGroup = eliteShipVoApi:getSkillEquipTypeAndGroup(skillKey)
                        if equipType then
                            local equipBgSp = CCSprite:createWithSpriteFrameName("eliteShip_equip.png")
                            equipBgSp:setAnchorPoint(ccp(0.5,0))
                            equipBgSp:setPosition(bgWidth/2,bgHeight-125)
                            cellBg:addChild(equipBgSp,2)

                            local equipLb = GetTTFLabelWrap(getlocal("playerPhoto_used"),G_getLS(20,16),CCSizeMake(equipBgSp:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                            equipLb:setPosition(getCenterPoint(equipBgSp))
                            equipBgSp:addChild(equipLb,1)
                        end

                        local iconBgSp = CCSprite:createWithSpriteFrameName(eliteShipVoApi:getSkillIconPic(skillKey))
                        iconBgSp:setPosition(bgWidth/2,bgHeight-80)
                        cellBg:addChild(iconBgSp,1)

                        local nameLb = GetTTFLabelWrap(eliteShipVoApi:getSkillNameStr(skillKey),G_getLS(20,16),CCSizeMake(bgWidth,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                        nameLb:setAnchorPoint(ccp(0.5,0.5))
                        nameLb:setPosition(bgWidth/2,bgHeight-150)
                        cellBg:addChild(nameLb,1)

                        local baseLvLb = GetTTFLabelWrap(getlocal("eliteShip_skillBaseLv",{eliteShipVoApi:getSkillBaseLevel(skillKey)}),G_getLS(20,16),CCSizeMake(bgWidth,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                        baseLvLb:setAnchorPoint(ccp(0.5,0.5))
                        baseLvLb:setPosition(bgWidth/2,30)
                        baseLvLb:setColor(G_subTitleColor)
                        cellBg:addChild(baseLvLb,1)

                        local infoItem = GetButtonItem("eliteShip_info1.png","eliteShip_info2.png","eliteShip_info2.png",showInfoHandler)
                        infoItem:setAnchorPoint(ccp(1,1))
                        infoItem:setPosition(bgWidth-9,bgHeight-9)

                        local infoMenu = CCMenu:createWithItem(infoItem)
                        infoMenu:setPosition(0,0)
                        infoMenu:setTouchPriority(-(self.layerNum-1)*20-4)
                        cellBg:addChild(infoMenu,1)

                        infoItem:setTag(100+cellIdx)
                    end
                end

                return cell
            elseif fn=="ccTouchBegan" then
                return true
            elseif fn=="ccTouchMoved" then
            elseif fn=="ccTouchEnded"  then
            end
        end
        local hd = LuaEventHandler:createHandler(tvCallBack)
        tableView=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(cellWidth,contentBg:getContentSize().height-10),nil)
        tableView:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
        tableView:setPosition(0,5)
        tableView:setMaxDisToBottomOrTop(50)
        contentBg:addChild(tableView,2)
    else
        local noCellLb = GetTTFLabelWrap(getlocal("eliteShip_prompt2"),G_t4,CCSizeMake(contentBg:getContentSize().width-100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        noCellLb:setAnchorPoint(ccp(0.5,0.5))
        noCellLb:setPosition(contentBg:getContentSize().width/2,contentBg:getContentSize().height/2)
        contentBg:addChild(noCellLb,1)
    end
    local function cancelHandler()
        PlayEffect(audioCfg.mouseClick)
        self:close()
    end
    
    local function okHandler()
        PlayEffect(audioCfg.mouseClick)
        if selectIdx==nil then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("eliteShip_prompt3"),28)
            do return end
        end

        local skillKey = skillList[selectIdx]
        local skillEquipGroup = eliteShipVoApi:getSkillEquipTypeAndGroup(skillKey)

        local function equipCallBack()
            if closeCallBack then
                closeCallBack(skillEquipGroup)
            end
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_successfulOperation"),28)
            self:close()
        end

        if skillEquipGroup == fleetGroup then -- 卸下
            eliteShipVoApi:takeOffSkill(equipCallBack,fleetGroup)
        else
            local function confirm()
                eliteShipVoApi:equipSkill(equipCallBack,fleetGroup,skillKey)
            end
            if skillEquipGroup==nil then
                confirm()
            else
                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirm,getlocal("dialog_title_prompt"),getlocal("eliteShip_prompt4"),nil,self.layerNum+1)
            end
        end
    end
    
    local cancelItem = GetButtonItem("common_cb_btn.png", "common_cb_btnDown.png", "common_cb_btnDown.png",cancelHandler,11,getlocal("cancel"),G_getLS(22,16))
    cancelItem:setPosition(self.dialogWidth/4, 48)

    local okItem = GetButtonItem("common_cy_btn.png", "common_cy_btnDown.png", "common_cy_btnDown.png",okHandler,11,getlocal("confirm"),G_getLS(22,16),37)
    okItem:setPosition(self.dialogWidth*3/4, 48)

    local function refreshBtnHandler()
        local btnLb = tolua.cast(okItem:getChildByTag(37),"CCLabelTTF")
        if btnLb then
            if fleetGroup == eliteShipVoApi:getSkillEquipTypeAndGroup(skillList[selectIdx]) then
                btnLb:setString(getlocal("accessory_unware"))
            else
                btnLb:setString(getlocal("confirm"))
            end
        end
    end
    okBtnLbRefreshHandler = refreshBtnHandler

    okBtnLbRefreshHandler()

    local btnMenu = CCMenu:createWithItem(okItem)
    btnMenu:addChild(cancelItem)
    btnMenu:setPosition(0,0)
    btnMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 7)
    self.bgLayer:addChild(btnMenu)
    
    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end)
    touchDialogBg:setTouchPriority(-(layerNum - 1) * 20 - 1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg, 1)
    
    sceneGame:addChild(self.dialogLayer, layerNum)
    self.dialogLayer:setPosition(ccp(0, 0))

    local topForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 10, 10), function()end)
    topForbidSp:setContentSize(CCSizeMake(self.dialogWidth,G_VisibleSizeHeight))
    topForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
    topForbidSp:setAnchorPoint(ccp(0.5, 0))
    topForbidSp:setPosition(contentBg:getPositionX(),contentBg:getPositionY())
    topForbidSp:setVisible(false)
    self.bgLayer:addChild(topForbidSp)

    local bottomForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 10, 10), function()end)
    bottomForbidSp:setContentSize(CCSizeMake(self.dialogWidth,G_VisibleSizeHeight))
    bottomForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
    bottomForbidSp:setAnchorPoint(ccp(0.5, 1))
    bottomForbidSp:setPosition(contentBg:getPositionX(),contentBg:getPositionY()-contentBg:getContentSize().height)
    bottomForbidSp:setVisible(false)
    self.bgLayer:addChild(bottomForbidSp)
end

function eliteShipSelectSkillSD:dispose()
    
    self.bgLayer = nil
    self = nil

end
