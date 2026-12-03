-- 战舰涂装 第2页
newBoatSkinDialogTab2={}

function newBoatSkinDialogTab2:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    nc.selectSysId = 1
    nc.layerList = {}
    nc.needRefreshTab1 = false
    nc.propLabelList = {} -- 持有道具数量label列表，用于刷新

	return nc
end

function newBoatSkinDialogTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent

    local topF = G_addScale9Sp(self.bgLayer, ccp(G_SW/2, G_SH - 79), "new_boatSkin_top_sc9.png", CCRect(320, 20, 1, 1), CCSizeMake(G_SW, 162), {childNum = 2, anchorCcp=ccp(0.5, 1)})
    G_addSp(self.bgLayer,ccp(G_VisibleSizeWidth/2,G_SH - 675),"new_boatSkin_bottom.png",{anchorCcp=ccp(0.5,1)})


    self:initTabMenu()
    self:initTypeSystem()
    self:initFuncBtn()
    self:ininPropList()

    -- boatSkinVoApi:showSkinUnlockSmallDialog(self.layerNum+1,self)

	return self.bgLayer
end

-- 获取所有标签页用到的道具列表（去重）
function newBoatSkinDialogTab2:getAllCostPropList()
    local propMap = {}
    local propList = {}
    local num = #boatSkinCfg.level
    
    for sysId=1,num do
        local sysCfgTb = boatSkinCfg.level[sysId]
        for _,cfg in pairs(sysCfgTb) do
            if cfg.cost then
                for propKey,_ in pairs(cfg.cost) do
                    if not propMap[propKey] then
                        propMap[propKey] = true
                        local item = {boatskin={[propKey..""]=1}}
                        item = FormatItem(item)
                        if item and item[1] then
                            table.insert(propList, item[1])
                        end
                    end
                end
            end
        end
    end
    table.sort(propList,function(a,b)
        local aNum = string.sub(a.key,2,2)
        local bNum = string.sub(b.key,2,2)
        return tonumber(aNum) < tonumber(bNum)
    end)
    
    return propList
end

-- 初始化道具总览列表
function newBoatSkinDialogTab2:ininPropList()
    local propList = self:getAllCostPropList()
    if not propList or #propList == 0 then
        return
    end
    
    self.propLabelList = {}
    
    -- 布局参数
    local propCount = #propList
    local iconW = 40
    local bgWidth = 98 -- new_boatSkin_pf 宽度
    local startX = 23
    local posY = G_SH - 260
    -- 计算道具间距：总可用宽度 = 屏幕宽度 - 左边距 - 右边距(与左边距对称) - 最后一个背景宽度
    -- 间距 = (总可用宽度) / (道具数量 - 1)
    local itemSpacing = (G_VisibleSizeWidth - startX * 2 - bgWidth) / (propCount - 1)
    
    for i,rd in ipairs(propList) do
        local posX = startX + (i - 1) * itemSpacing
        
        -- 创建数量背景作为父节点
        local numBg = CCSprite:createWithSpriteFrameName("new_boatSkin_pf.png")
        numBg:setAnchorPoint(ccp(0, 0.5))
        numBg:setPosition(posX, posY)
        self.bgLayer:addChild(numBg, 3)
        
        local bgW = numBg:getContentSize().width
        local bgH = numBg:getContentSize().height
        
        -- 创建道具图标（无背景），中心点压着背景最左侧中心
        local icon = G_addItem(numBg, self.layerNum + 1, ccp(0, bgH / 2), iconW, rd, {
            isNoBg = true, 
            isShowNum = false, 
            callFun = nil, 
            anchorCcp = ccp(0.5, 0.5),
            childNum = 2,
        })
        
        -- 获取持有数量，数量在背景中心点
        local hasNum = boatSkinVoApi:getPropNumByKey(rd.key)
        local numLb = GetTTFLabel(FormatNumber(hasNum), G_getLS(18, 16))
        numLb:setAnchorPoint(ccp(0.5, 0.5))
        numLb:setPosition(bgW / 2, bgH / 2)
        numBg:addChild(numLb)
        
        -- 保存label引用用于刷新
        self.propLabelList[rd.key] = numLb
    end
end

-- 刷新道具持有数量
function newBoatSkinDialogTab2:refreshPropList()
    if self.propLabelList then
        for key,lb in pairs(self.propLabelList) do
            local hasNum = boatSkinVoApi:getPropNumByKey(key)
            lb:setString(FormatNumber(hasNum))
        end
    end
end

function newBoatSkinDialogTab2:initTabMenu()
    local allTabs = {}
    local function tabChangeStatus(flag)
        local tabBtnItem = allTabs[self.selectSysId] 
        if tabBtnItem then
            tabBtnItem:setEnabled(flag)
            local tabBtnLabel=tolua.cast(tabBtnItem:getChildByTag(31),"CCLabelTTF")
            if tabBtnLabel then
                if flag==true then
                    tabBtnLabel:setColor(G_tabTitleColorUnselected)
                else
                    tabBtnLabel:setColor(G_tabTitleColorSelected)
                end
            end
        end
    end
    local function clickTabHandler(tag)
        if self.selectSysId~=tag then
            tabChangeStatus(true)
            self.selectSysId = tag
            tabChangeStatus(false)
            self:showTypeLayer()
        end
    end
    local num = #boatSkinCfg.level
    local posXTb = G_getIconSequencePosx(2,160,G_VisibleSizeWidth/2,num)
    local tabMenu = CCMenu:create()
    local picName,picNameDown = G_getTabPicName(3)
    for k=1,num do
        local tabItem = CCMenuItemImage:create(picName,picNameDown,picNameDown)
        tabItem:registerScriptTapHandler(clickTabHandler)
        tabItem:setAnchorPoint(ccp(0.5,1))
        tabItem:setPosition(posXTb[k],G_VisibleSizeHeight-173)
        tabItem:setScale((G_VisibleSizeWidth/num-5)/tabItem:getContentSize().width)
        tabMenu:addChild(tabItem)
        tabItem:setTag(k)
        allTabs[k] = tabItem

        local lb=GetTTFLabelWrap(getlocal("alienArms_ship_name"..boatSkinVoApi:getTypeIdByIdx(k)),G_getLS(22,18),CCSizeMake(150,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        lb:setPosition(CCPointMake(tabItem:getContentSize().width/2,tabItem:getContentSize().height/2))
        tabItem:addChild(lb,1)
        lb:setScale(1/tabItem:getScale())
        lb:setTag(31)
        if k~=1 then
            lb:setColor(G_tabTitleColorUnselected)
        else
            tabItem:setEnabled(false)
            lb:setColor(G_tabTitleColorSelected)
        end
    end
    tabMenu:setPosition(0,0)
    tabMenu:setTouchPriority(-(self.layerNum-1)*20-3)
    self.bgLayer:addChild(tabMenu,2)

end

function newBoatSkinDialogTab2:showTypeLayer()
    if self.layerList then
        for k,v in pairs(self.layerList) do
            if k==self.selectSysId then
                v:setPosition(0,0)
                v:setVisible(true)
            else
                v:setPosition(-9999,-9999)
                v:setVisible(false)
            end
        end
    end
    self:initFuncBtn()
end

function newBoatSkinDialogTab2:initTypeSystem()
    
    local num = #boatSkinCfg.level
    for k=1,num do 
        self:initTypeLayer(k)
    end
end

function newBoatSkinDialogTab2:initTypeLayer(sysId)

    if self.layerList[sysId] then
        self.layerList[sysId]:removeFromParentAndCleanup(true)
        self.layerList[sysId] = nil
    end

    local contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,1,1),function()end)
    contentBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    contentBg:setAnchorPoint(ccp(0,0))
    contentBg:setPosition(0,0)
    contentBg:setTouchPriority(-(self.layerNum-1)*20-2)
    contentBg:setOpacity(0)
    self.bgLayer:addChild(contentBg,1)
    self.layerList[sysId] = contentBg
    if self.selectSysId~=sysId then
        contentBg:setVisible(false)
    end

    local bgWidth = contentBg:getContentSize().width
    local bgHeight = contentBg:getContentSize().height

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local topBg = CCSprite:create("public/boatRace/boatSkin/boatSkin_skinDisBg_new.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    topBg:setAnchorPoint(ccp(0.5,1))
    topBg:setPosition(bgWidth/2,G_SH - 79)
    -- if G_VisibleSizeHeight<=960 then
    --     topBg:setScale(0.9)
    -- else
    --     topBg:setScale(1.1)
    -- end
    contentBg:addChild(topBg)
    self.topBg = topBg

    -- local fleetTypeLb = GetTTFLabelWrap(getlocal("boatSkin_systemTab"..sysId),G_t5,CCSizeMake(bgWidth-100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    -- fleetTypeLb:setAnchorPoint(ccp(0.5,1))
    -- fleetTypeLb:setPosition(bgWidth/2,bgHeight-10)
    -- contentBg:addChild(fleetTypeLb)

    local typeId = boatSkinVoApi:getTypeIdByIdx(sysId)
    local fleetKey = boatSkinCfg.typeList[typeId].pic
    local fleetCfg = G_getFleetCfgByKey(fleetKey)
    local fleetBigSp = CCSprite:createWithSpriteFrameName(fleetCfg.iconBig)
    fleetBigSp:setAnchorPoint(ccp(0.5,1))
    fleetBigSp:setPosition(bgWidth/2,G_getH(self.topBg) - 272)
    -- if G_VisibleSizeHeight<=960 then
    --     fleetBigSp:setScale(0.75)
    -- else
    --     fleetBigSp:setScale(0.85)
    -- end
    self.topBg:addChild(fleetBigSp)

    local sysLevel = boatSkinVoApi:getSkinSysLv(sysId)
    local sysLvStr = G_LV()..sysLevel
    if sysLevel>=boatSkinVoApi:getUpgradeMaxLevel() then
        sysLvStr = sysLvStr.." ("..getlocal("donatePointMax")..")"
    end
    local sysLvLb = GetTTFLabelWrap(sysLvStr,25,CCSizeMake(bgWidth-50,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    sysLvLb:setAnchorPoint(ccp(0.5,0))
    sysLvLb:setPosition(bgWidth/2,63)
    self.topBg:addChild(sysLvLb)

    local posY = topBg:getPositionY()-topBg:getContentSize().height*topBg:getScale()-15

    local unlockStr = boatSkinVoApi:getNextUnlockPrompt(sysId)
    if unlockStr then
        local unlockPrompt = GetTTFLabelWrap(unlockStr,G_t15,CCSizeMake(bgWidth-30,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
        unlockPrompt:setAnchorPoint(ccp(0.5,0))
        unlockPrompt:setPosition(bgWidth/2,22)
        self.topBg:addChild(unlockPrompt)
        -- posY = posY - unlockPrompt:getContentSize().height - 15
    end

    -- -- 属性数据 背景
    -- local bottomBg = LuaCCScale9Sprite:createWithSpriteFrameName("seMaster_panelBg.png",CCRect(54, 54, 2, 2),function()end)
    -- bottomBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-40,posY-220))
    -- bottomBg:setAnchorPoint(ccp(0.5,1))
    -- bottomBg:setPosition(G_VisibleSizeWidth/2,posY)
    -- contentBg:addChild(bottomBg)

    
    local bottomBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_seMaster_new_header1.png",CCRect(0, 52, 636, 3),function()end)
    bottomBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-20,271))
    bottomBg:setAnchorPoint(ccp(0.5,0))
    local by = G_isIPad(30, 171)
    if G_isIphoneX() == true then
        by = 171 + 110
    end
    bottomBg:setPosition(G_VisibleSizeWidth/2,by)
    contentBg:addChild(bottomBg)

    -- local attTitleBg=CCSprite:createWithSpriteFrameName("acc_yellow_light_bg.png")
    -- attTitleBg:setAnchorPoint(ccp(0.5,1))
    -- attTitleBg:setPosition(bottomBg:getContentSize().width/2,bottomBg:getContentSize().height)
    -- bottomBg:addChild(attTitleBg)

    local fleetAttLb = GetTTFLabelWrap(getlocal("boatSkin_systemUpTitle"),G_t5,CCSizeMake(bottomBg:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    fleetAttLb:setAnchorPoint(ccp(0.5,1))
    fleetAttLb:setPosition(bottomBg:getContentSize().width/2,bottomBg:getContentSize().height-5)
    bottomBg:addChild(fleetAttLb)

    local sysAttTb = boatSkinVoApi:getSkinSysAtt(sysId)
    local nextLvAtt = nil
    if sysLevel<boatSkinVoApi:getUpgradeMaxLevel() then
        nextLvAtt = boatSkinVoApi:getSkinSysAtt(sysId,sysLevel+1)
    end
    attPosY = G_getH(bottomBg) - 59 --fleetAttLb:getPositionY()-fleetAttLb:getContentSize().height-20
    for k,v in pairs(sysAttTb) do
        if v[2] and v[2]>0 then
            if k%4==2 then
                local bg = G_addSp(bottomBg,ccp(G_getW(bottomBg)/2,attPosY),"new_boatSkin_attr_f.png",{scaleX = 0.98, scaleY = 0.98, childNum = 0, anchorCcp=ccp(0.5,0.5)})
            end
            
            local attNameLb = GetTTFLabelWrap(getlocal("superEquip_attUp_"..v[1]),G_getLS(22,18),CCSizeMake(G_getLS(bottomBg:getContentSize().width/4-50,150),0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
            attNameLb:setAnchorPoint(ccp(0,0.5))
            attNameLb:setPosition(((k+1)%2)*bottomBg:getContentSize().width/2 + 10,attPosY)
            attNameLb:setColor(G_subTitleColor)
            bottomBg:addChild(attNameLb)

            local attValueLb = GetTTFLabel(redEquipVoApi:getEffectValueStr(v[1],v[2]),G_getLS(22,16))
            attValueLb:setAnchorPoint(ccp(0,0.5))
            attValueLb:setPosition(attNameLb:getPositionX()+attNameLb:getContentSize().width+5,attNameLb:getPositionY())
            bottomBg:addChild(attValueLb)

            if nextLvAtt and nextLvAtt[k] then
                local skinAddAttLb = GetTTFLabel("("..redEquipVoApi:getEffectValueStr(nextLvAtt[k][1],nextLvAtt[k][2],true)..")",G_getLS(20,16))
                skinAddAttLb:setAnchorPoint(ccp(0,0.5))
                skinAddAttLb:setPosition(attValueLb:getPositionX()+attValueLb:getContentSize().width+15,attValueLb:getPositionY())
                skinAddAttLb:setColor(G_ColorEquipGreen)
                bottomBg:addChild(skinAddAttLb)
            end

            if k%2==0 then
                attPosY = attPosY - 42 --attNameLb:getContentSize().height - G_is5x(25,5)
            end
        end
    end
end

function newBoatSkinDialogTab2:initFuncBtn()

    local posX = G_VisibleSizeWidth*3/4 + 50
    local btnPosY = 100
    self.propEnough = {true,true,true,true}
    if self.funcMenu==nil then
        self.funcMenu = CCMenu:create()

        local function funcHandler(tag)
            if tag==1 then
                G_closeAllCommonDialog()
                boatRaceVoApi:showShopDialog(3)
            elseif tag==2 then
                boatSkinVoApi:showBookSmallDialog(self.layerNum+1,self)
            else
                if self.propEnough[self.selectSysId]==false then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("notenoughprop"),28)
                    do return end
                end
                local function upgradeCallBack(fn,data)
                    local ret,sData = base:checkServerData(data)
                    if ret==true then
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_successfulOperation"),28)
                        local sysCfg = boatSkinVoApi:getSysLevelCfg(self.selectSysId,boatSkinVoApi:getSkinSysLv(self.selectSysId))
                        if sysCfg.unlock then
                            boatSkinVoApi:showSkinUnlockSmallDialog(self.layerNum+1,self,sysCfg.unlock)
                        end
                        self.needRefreshTab1 = true
                        self:initTypeLayer(self.selectSysId)
                        self:initFuncBtn()
                        self:refreshPropList()
                    end
                end
                socketHelper:boatSkinLevelUp(upgradeCallBack,self.selectSysId)
            end 
        end

        local gotoItem = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",funcHandler,nil,getlocal("boatSkin_funcBtn1"),25)
        gotoItem:setAnchorPoint(ccp(1,0))
        gotoItem:setPosition(G_VisibleSizeWidth/2-40,45)
        self.funcMenu:addChild(gotoItem)
        gotoItem:setTag(1)

        local bookItem = GetButtonItem("new_boatSkin_btn_book.png","new_boatSkin_btn_book.png","new_boatSkin_btn_book.png",funcHandler,nil,"",25)
        bookItem:setAnchorPoint(ccp(1,1))
        bookItem:setPosition(G_VisibleSizeWidth - 20,G_SH - 582)
        self.funcMenu:addChild(bookItem)
        bookItem:setTag(2)

        self.upgradeItem = GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",funcHandler,nil,getlocal("boatSkin_funcBtn3"),25)
        self.upgradeItem:setAnchorPoint(ccp(0,0))
        self.upgradeItem:setPosition(G_VisibleSizeWidth/2+40,45)
        self.funcMenu:addChild(self.upgradeItem)
        self.upgradeItem:setTag(3)

        self.funcMenu:setPosition(0,0)
        self.funcMenu:setTouchPriority(-(self.layerNum-1)*20-4)
        self.bgLayer:addChild(self.funcMenu,2)
    end

    if self.costBg~=nil then
        self.costBg:removeFromParentAndCleanup(true)
        self.costBg = nil
    end

    local sysLevel= boatSkinVoApi:getSkinSysLv(self.selectSysId)
    if sysLevel<boatSkinVoApi:getUpgradeMaxLevel() then
        if self.upgradeItem then
            self.upgradeItem:setEnabled(true)
        end
        local sysCfg = boatSkinVoApi:getSysLevelCfg(self.selectSysId,sysLevel+1)
        if sysCfg.cost then
            -- 在按钮上方创建一个节点容器用于居中布局
            local node_cost = G_addNode(self.upgradeItem, ccp(0, G_getH(self.upgradeItem) + 18), {
                anchorCcp = ccp(0.5, 0.5),
            })
            
            local totalWidth = 0
            local itemList = {}
            
            -- 先创建所有道具图标和数量label，计算总宽度
            for k,v in pairs(sysCfg.cost) do
                local item = {boatskin={[k..""]=v}}
                item = FormatItem(item)
                item = item[1]
                
                local rd = G_addItem(node_cost, self.layerNum + 1, ccp(0, G_getH(node_cost) / 2), 40, item, {
                    isNoBg = true, 
                    isShowNum = false, 
                    callFun = nil, 
                    anchorCcp = ccp(0, 0.5)
                })
                
                -- 只显示消耗数量
                local ctLb = G_addLb(node_cost, ccp(G_getW(rd, true) + 5, G_getH(node_cost) / 2), item.num, G_getLS(20, 20), {anchorCcp = ccp(0, 0.5)})
                
                local hasNum = boatSkinVoApi:getPropNumByKey(item.key)
                if hasNum < item.num then
                    self.propEnough[self.selectSysId] = false
                    ctLb:setColor(G_ColorRedFlower)
                else
                    ctLb:setColor(G_ColorEquipGreen)
                end
                
                local itemWidth = G_getW(ctLb, true) + G_getW(rd, true) + 5
                table.insert(itemList, {rd = rd, lb = ctLb, width = itemWidth})
                totalWidth = totalWidth + itemWidth + 10 -- 10为道具间距
            end
            
            -- 去掉最后一个间距
            if #itemList > 0 then
                totalWidth = totalWidth - 10
            end
            
            -- 重新排列道具位置
            local currentX = 0
            for i,itemData in ipairs(itemList) do
                itemData.rd:setPositionX(currentX)
                itemData.lb:setPositionX(currentX + G_getW(itemData.rd, true) + 5)
                currentX = currentX + itemData.width + 10
            end
            
            -- 设置容器尺寸和位置居中
            node_cost:setContentSize(CCSizeMake(totalWidth, 1))
            node_cost:setPositionX(G_getW(self.upgradeItem) * 0.5)
            node_cost:setAnchorPoint(ccp(0.5, 0.5))
            
            self.costBg = node_cost
        end
    else
        if self.upgradeItem then
            self.upgradeItem:setEnabled(false)
        end
    end
end

function newBoatSkinDialogTab2:dispose()
	
	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer = nil
	end
    spriteController:removeTexture("public/boatRace/boatSkin/boatSkin_skinDisBg_new.jpg")


	self = nil
end
