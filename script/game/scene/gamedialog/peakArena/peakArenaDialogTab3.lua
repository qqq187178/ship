-- 巅峰竞技场 提升属性
peakArenaDialogTab3={}
function peakArenaDialogTab3:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.selectShipList = {}

    spriteController:addPlist("public/serverCompetition/serverCompetitionImage.plist")
    spriteController:addTexture("public/serverCompetition/serverCompetitionImage.pvr.ccz")

    return nc
end

function peakArenaDialogTab3:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self:initContent()
    return self.bgLayer
end

function peakArenaDialogTab3:initContent()

    local function showInfoHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local strTb = {getlocal("peakArena_buffInfo1"),getlocal("peakArena_buffInfo2"),getlocal("peakArena_buffInfo3")}
        tipShowSmallDialog:showStrInfo(self.layerNum+1,true,true,nil,getlocal("ladder_help_subtitle_1_2"),strTb,nil,23)
    end
    local infoItem = GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",showInfoHandler)
    infoItem:setAnchorPoint(ccp(0,0.5))
    infoItem:setPosition(30,G_VisibleSizeHeight-205)

    local topDescLb  = GetTTFLabelWrap(getlocal("peakArena_buffCoseDesc"),G_t15,CCSizeMake(500,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    topDescLb:setAnchorPoint(ccp(0,0.5))
    topDescLb:setPosition(infoItem:getPositionX()+infoItem:getContentSize().width+10,infoItem:getPositionY())
    self.bgLayer:addChild(topDescLb)

    local posY1,posY2 = topDescLb:getPositionY()-topDescLb:getContentSize().height/2-20,30

    self.cellWidth = G_VisibleSizeWidth-50
    self.cellHeight = 200
    self.sidList = peakArenaCfg.buyAtt
    self.tvNum = SizeOfTable(self.sidList)
    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd=LuaEventHandler:createHandler(tvCallBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.cellWidth,posY1-posY2-10),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(ccp(25,posY2+5))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(80)

    local topForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 10, 10), function()end)
    topForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    topForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    topForbidSp:setAnchorPoint(ccp(0.5, 0))
    topForbidSp:setPosition(G_VisibleSizeWidth/2,posY1)
    topForbidSp:setVisible(false)
    self.bgLayer:addChild(topForbidSp)

    local  bottomForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 10, 10), function()end)
    bottomForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    bottomForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    bottomForbidSp:setAnchorPoint(ccp(0.5, 1))
    bottomForbidSp:setPosition(G_VisibleSizeWidth/2,posY2)
    bottomForbidSp:setVisible(false)
    self.bgLayer:addChild(bottomForbidSp)

end

function peakArenaDialogTab3:refreshTv()
    if self.tv then
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function peakArenaDialogTab3:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.tvNum
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(self.cellWidth,self.cellHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local index = idx+1
        local cellCfg = self.sidList[index]

        if cellCfg then

            local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("serverCompete_cell_other.png",CCRect(45, 45, 10, 10),function()end)
            backSprie:setContentSize(CCSizeMake(self.cellWidth,self.cellHeight-8))
            backSprie:setAnchorPoint(ccp(0,0))
            backSprie:setPosition(0,4)
            backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
            cell:addChild(backSprie)

            local bgWidth = backSprie:getContentSize().width
            local bgHeight = backSprie:getContentSize().height

            local buffIconSp = CCSprite:createWithSpriteFrameName("peakArena_buff_"..cellCfg.key..".png")
            buffIconSp:setAnchorPoint(ccp(0,0.5))
            buffIconSp:setPosition(20,bgHeight/2+20)
            backSprie:addChild(buffIconSp)

            local buffLv = peakArenaVoApi:getBuffLevel(cellCfg.key)
            local buffLvLb = GetTTFLabelWrap(G_LV()..buffLv.." / "..cellCfg.maxLv,20,CCSizeMake(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
            buffLvLb:setAnchorPoint(ccp(0.5,1))
            buffLvLb:setPosition(buffIconSp:getPositionX()+buffIconSp:getContentSize().width/2,buffIconSp:getPositionY()-buffIconSp:getContentSize().height/2-15)
            backSprie:addChild(buffLvLb)

            local posX = buffIconSp:getPositionX()+buffIconSp:getContentSize().width+15
            local posY = bgHeight-20
            local oneRowNum = 3
            local oneRowHei = 35
            local posXTb = G_getIconSequencePosx(1,150,posX,oneRowNum)
            local buffAtt = peakArenaVoApi:getBuffAttUp(cellCfg.key)
            local attTb = superEquipVoApi:getEquipAttUpForShow(buffAtt)
            local attNameWidth = (index==3 or index==4) and 300 or 80
            for k,v in pairs(attTb) do
                local attNameLb = nil
                if index==3 or index==4 then
                    attNameLb = GetTTFLabel(getlocal("superEquip_attUp_"..v[1]),G_getLS(20,16))
                else
                    attNameLb = GetTTFLabelWrap(getlocal("superEquip_attUp_"..v[1]),G_getLS(20,15),CCSizeMake(80,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                end
                attNameLb:setAnchorPoint(ccp(0,1))
                attNameLb:setPosition(posXTb[(k-1)%oneRowNum+1],posY-math.floor((k-1)/oneRowNum)*oneRowHei)
                backSprie:addChild(attNameLb,1)

                local attLbAdd=GetTTFLabelWrap(redEquipVoApi:getEffectValueStr(v[1],v[2]),G_getLS(20,15),CCSizeMake(70,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                attLbAdd:setAnchorPoint(ccp(0,0.5))
                attLbAdd:setPosition(attNameLb:getPositionX()+attNameLb:getContentSize().width + 5,attNameLb:getPositionY()-attNameLb:getContentSize().height/2)
                backSprie:addChild(attLbAdd,1)
            end

            -- 购买buff需要消耗的船的数量
            local st = peakArenaVoApi:getStartTime()
            local shipReduce = warTechVoApi:getAddNumByDes(23, st)
            local costShip_real = cellCfg.costShip - shipReduce

            local function upgradeHandler()
                if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                    if G_checkClickEnable()==false then
                        do return end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)
                    if peakArenaVoApi:checkPeakStatus1(1)==false then
                        do return end
                    end
                    if peakArenaVoApi:checkPeakStatus2(3)==false then
                        do return end
                    end
                    if self.selectShipList[cellCfg.key]==nil then
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("peakArena_buffPrompt"),28)
                        do return end
                    end
                    if peakArenaVoApi:getCanUseFleetNum(self.selectShipList[cellCfg.key])<costShip_real then
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("peakArena_buffPrompt2"),28)
                        do return end
                    end
                    local function confirm()
                        local function upgradeCallBack(fn,data)
                            local ret,sData=base:checkServerData(data)
                            if ret==true then
                                local newBuffLv = peakArenaVoApi:getBuffLevel(cellCfg.key)
                                if newBuffLv>buffLv then
                                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("peakArena_buffUpgradePrompt1"),28)
                                else
                                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("peakArena_buffUpgradePrompt2"),28)
                                end
                                self:refreshTv()
                            end
                        end
                        socketHelper:peakArenaBuyBuff(upgradeCallBack,index,"a"..self.selectShipList[cellCfg.key])
                    end
                    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirm,getlocal("dialog_title_prompt"),getlocal("peakArena_buffPrompt1",{costShip_real,G_getFleetName(self.selectShipList[cellCfg.key])}),nil,self.layerNum+1)
                end
            end
            local upgradeItem=GetButtonItem6("peakArena_btn.png",upgradeHandler,getlocal("peakArena_upgradeBuff"),G_getLS(20,16))
            upgradeItem:setAnchorPoint(ccp(1,0))
            upgradeItem:setPosition(bgWidth-20,15)

            local operatorBtn=CCMenu:createWithItem(upgradeItem)
            operatorBtn:setPosition(0,0)
            operatorBtn:setTouchPriority(-(self.layerNum-1)*20-3)
            backSprie:addChild(operatorBtn,2)

            if peakArenaVoApi:getBuffLevel(cellCfg.key)>=cellCfg.maxLv then
                local maxLvLb = GetTTFLabelWrap(getlocal("alliance_lvmax"),G_getLS(20,16),CCSizeMake(200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                maxLvLb:setAnchorPoint(ccp(0,0.5))
                maxLvLb:setPosition(posX,65)
                maxLvLb:setColor(G_PropertyColor22)
                backSprie:addChild(maxLvLb,1)

                upgradeItem:setEnabled(false)
            else
                local function selectShipHandler()
                    if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                        if G_checkClickEnable()==false then
                            do return end
                        else
                            base.setWaitTime=G_getCurDeviceMillTime()
                        end
                        PlayEffect(audioCfg.mouseClick)
                        if peakArenaVoApi:checkPeakStatus1(1)==false then
                            do return end
                        end
                        local function selectCallBack(id)
                            self.selectShipList[cellCfg.key] = id
                            self:refreshTv()
                        end
                        tacticalVoApi:showSelectFleetSmallDialog(self.selectShipList[cellCfg.key],costShip_real,self.layerNum+1,selectCallBack,cellCfg.key)
                    end
                end
                if self.selectShipList[cellCfg.key]==nil then
                    
                    local selectShipItem = GetButtonItem6("peakArena_addShip.png",selectShipHandler)
                    selectShipItem:setAnchorPoint(ccp(0,0))
                    selectShipItem:setPosition(posX,upgradeItem:getPositionY())
                    operatorBtn:addChild(selectShipItem)

                    local selectShipLb = GetTTFLabelWrap(getlocal("peakArena_selectShip"),G_getLS(20,16),CCSizeMake(200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                    selectShipLb:setAnchorPoint(ccp(0,1))
                    selectShipLb:setPosition(selectShipItem:getPositionX()+selectShipItem:getContentSize().width+10,selectShipItem:getPositionY()+selectShipItem:getContentSize().height)
                    backSprie:addChild(selectShipLb,1)

                    local shipNumLb = GetTTFLabel("0/"..costShip_real,G_getLS(20,16))
                    shipNumLb:setAnchorPoint(ccp(0,0))
                    shipNumLb:setPosition(selectShipLb:getPositionX(),selectShipItem:getPositionY())
                    backSprie:addChild(shipNumLb,1)
                else
                    local fleetCfg = tankCfg[self.selectShipList[cellCfg.key]]
                    local shipIconSp = LuaCCSprite:createWithSpriteFrameName(fleetCfg.icon,selectShipHandler)
                    shipIconSp:setAnchorPoint(ccp(0,0))
                    shipIconSp:setPosition(posX,upgradeItem:getPositionY())
                    shipIconSp:setTouchPriority(-(self.layerNum-1)*20-3)
                    shipIconSp:setScale(80/shipIconSp:getContentSize().height)
                    backSprie:addChild(shipIconSp)

                    local shipNameLb = GetTTFLabelWrap(getlocal(fleetCfg.name),G_getLS(20,16),CCSizeMake(135,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                    shipNameLb:setAnchorPoint(ccp(0,1))
                    shipNameLb:setPosition(shipIconSp:getPositionX()+shipIconSp:getContentSize().width*shipIconSp:getScale()+5,shipIconSp:getPositionY()+shipIconSp:getContentSize().height*shipIconSp:getScale())
                    backSprie:addChild(shipNameLb,1)

                    local shipNumLb = GetTTFLabel(tankVoApi:getTankCountByItemId(self.selectShipList[cellCfg.key]).."/"..costShip_real,G_getLS(20,16))
                    shipNumLb:setAnchorPoint(ccp(0,0.5))
                    shipNumLb:setPosition(shipNameLb:getPositionX()+shipNameLb:getContentSize().width+5,shipNameLb:getPositionY()-shipNameLb:getContentSize().height/2)
                    backSprie:addChild(shipNumLb,1)
                    if peakArenaVoApi:getCanUseFleetNum(self.selectShipList[cellCfg.key])<costShip_real then
                        shipNumLb:setColor(G_ColorRedFlower)
                    end

                    local percentLb = GetTTFLabelWrap(getlocal("peakArena_upgradePercent",{peakArenaVoApi:getUpgradePercentStr(self.selectShipList[cellCfg.key],cellCfg.key)}),G_getLS(20,16),CCSizeMake(200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
                    percentLb:setAnchorPoint(ccp(0,0))
                    percentLb:setPosition(shipNameLb:getPositionX(),shipIconSp:getPositionY())
                    backSprie:addChild(percentLb,1)
                end
            end
        end
        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then
    elseif fn=="ccTouchEnded"  then
    end
end

function peakArenaDialogTab3:dispose()

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil

    spriteController:removePlist("public/serverCompetition/serverCompetitionImage.plist")
    spriteController:removeTexture("public/serverCompetition/serverCompetitionImage.pvr.ccz")
end
