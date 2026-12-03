accessoryBagDialog=commonDialog:new()

function accessoryBagDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.parent=nil
    nc.subTabs={}
    nc.curTab=1
    nc.aData=nil
    nc.fData=nil
    nc.pData=nil
    nc.tv1=nil
    nc.tv2=nil
    nc.tv3=nil
    -- nc.tabShop=nil
    nc.gridWidth=0

    nc.aFiltType = {} -- 配件选择的过滤类型
    nc.aFiltData = nil -- 配件过滤的数据

    nc.fFiltType = {} -- 碎片选择的过滤类型
    nc.fFiltData = nil -- 碎片过滤的数据

    if G_isPressedPkg()==false then
		CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/accessoryImage.plist")
	else
	end

    G_ap("boatImage/pressedPkg/accessoryNew/accessoryImage5")

    return nc
end

function accessoryBagDialog:resetTab()

    self.subTabs = {}
    local itemArr = CCArray:create()
    local tabStr = {getlocal("accessory"),getlocal("fragment"),getlocal("accessory_material")}
    for k,v in pairs(tabStr) do
        local function tabSubClick(tag)
            return self:switchSubTab(tag)
        end
        local tabBtnItem = CCMenuItemImage:create("ladder_tab_btn.png","ladder_tab_btn_down.png","ladder_tab_btn_down.png")
        tabBtnItem:setAnchorPoint(CCPointMake(0.5,0.5))
        tabBtnItem:registerScriptTapHandler(tabSubClick)
        tabBtnItem:setTag(k)
        tabBtnItem:setPosition(ccp(tabBtnItem:getContentSize().width*(0.5+(k-1)),56.5))
        self.subTabs[k]=tabBtnItem

        local lb=GetTTFLabelWrap(v,22,CCSizeMake(tabBtnItem:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        lb:setPosition(CCPointMake(tabBtnItem:getContentSize().width/2,tabBtnItem:getContentSize().height/2))
        lb:setColor(ccc3(283,247,255))
        lb:setTag(31)
        tabBtnItem:addChild(lb)

        itemArr:addObject(tabBtnItem)

        -- 碎片页签上的红点
        if k == 2 then
            self.redPointFrag = G_addSp(tabBtnItem, ccp(G_getW(tabBtnItem),G_getH(tabBtnItem)), "NumBg.png", {anchorCcp=ccp(1, 1), childNum=1, scale=0.7})
            local isEnough = accessoryVoApi:getLocalBuildBubbleFlag(2)
            self.redPointFrag:setVisible(isEnough)
        end
    end
    local tabBtn = CCMenu:createWithArray(itemArr)
    tabBtn:setTouchPriority(-(self.layerNum-1)*20-5)
    tabBtn:setPosition(0,0)
    self.bgLayer:addChild(tabBtn,3)

    self.panelLineBg:setContentSize(CCSizeMake(self.panelLineBg:getContentSize().width,G_VisibleSizeHeight-95-2-95-70))
    self.panelLineBg:setAnchorPoint(ccp(0.5,1))
    self.panelLineBg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-95-70))

    local function closeCallBack()
        self:close()
    end
    G_addBottomBackBtn(self.bgLayer,closeCallBack,2,-(self.layerNum-1)*20-5)
end

function accessoryBagDialog:doUserHandler()
    self:initBackground()
    self.gridWidth=(self.bgLayer:getContentSize().width-70)/4-10
    self:switchSubTab(1,false)
    local function onRefresh(event,data)
        self:refresh(data)
    end
    self.refreshListener=onRefresh
    eventDispatcher:addEventListener("accessory.data.refresh",self.refreshListener)
end

function accessoryBagDialog:refresh(data)
    for k,v in pairs(data.type) do
        if(v==1)then
            self.aData=accessoryVoApi:getAccessoryBag()
            if(self.aData==nil)then
                self.aData={}
            end
            local aCount = SizeOfTable(self.aData)
            self:processAccessoryData()
            self:filtProcess(1)
            if self.countBgA then
                local countLb = tolua.cast(self.countBgA:getChildByTag(101),"CCLabelTTF")
                countLb:setString(aCount.."/"..accessoryCfg.aCapacity)
            end
        elseif(v==2)then
            self.fData=accessoryVoApi:getFragmentBag()
            if(self.fData==nil)then
                self.fData={}
            end
            local fCount = SizeOfTable(self.fData)
            self:filtProcess(2)
            if self.countBgF then
                local countLb = tolua.cast(self.countBgF:getChildByTag(101),"CCLabelTTF")
                countLb:setString(fCount.."/"..accessoryCfg.fCapacity)
            end

            local isEnough = accessoryVoApi:getLocalBuildBubbleFlag(2)
            if self.redPointFrag and tolua.cast(self.redPointFrag, "LuaCCSprite") then
                self.redPointFrag:setVisible(isEnough)
            end
            
        elseif(v==3)then
            self.pData={}
            for pid,num in pairs(accessoryVoApi:getPropNums()) do
                if(num>0)then
                    table.insert(self.pData,{id=pid,num=num})
                end
            end 
            self.pCount = SizeOfTable(self.pData)
            local function sortFunc(a,b)
                return accessoryCfg.propCfg[a.id].index<accessoryCfg.propCfg[b.id].index
            end
            table.sort(self.pData,sortFunc)
            if(self.tv3~=nil)then
                local recordPoint = self.tv3:getRecordPoint()
                self.tv3:reloadData()
                self.tv3:recoverToRecordPoint(recordPoint)
            end
        end
    end

    self:refreshTopPropNum()
end

function accessoryBagDialog:initBackground()
    -- local function nilFun()
    -- end
    -- local capInSet = CCRect(20, 20, 10, 10);
    -- self.panelLineBg = LuaCCScale9Sprite:createWithSpriteFrameName("panelLineBg.png",capInSet,nilFun)
    -- self.panelLineBg:setAnchorPoint(ccp(0,0))
    -- self.panelLineBg:setPosition(ccp(30,175))
    -- self.panelLineBg:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-60,self.bgLayer:getContentSize().height-380))
    -- self.bgLayer:addChild(self.panelLineBg)
    -- local tabStr={getlocal("accessory"),getlocal("fragment"),getlocal("accessory_material")}
    -- if(base.ecshop==1)then
    --     table.insert(tabStr,getlocal("code_gift"))
    -- end
    -- for k,v in pairs(tabStr) do
    --     local subTabBtn=CCMenu:create()
    --     local tabPicName,tabPicNameDown = G_getTabPicName(3)
    --     local subTabItem=CCMenuItemImage:create(tabPicName, tabPicNameDown,tabPicNameDown)
    --     subTabItem:setAnchorPoint(ccp(0,0))
    --     local function tabSubClick(idx)
    --         return self:switchSubTab(idx)
    --     end
    --     subTabItem:registerScriptTapHandler(tabSubClick)
    --     local lb=GetTTFLabelWrap(v,20,CCSizeMake(subTabItem:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    --     lb:setPosition(CCPointMake(subTabItem:getContentSize().width/2,subTabItem:getContentSize().height/2))
    --     subTabItem:addChild(lb)
    --     self.subTabs[k]=subTabItem
    --     subTabBtn:addChild(subTabItem)
    --     subTabItem:setTag(k)
    --     subTabBtn:setPosition(ccp((k-1)*subTabItem:getContentSize().width+30,self.bgLayer:getContentSize().height-210))
    --     subTabBtn:setTouchPriority(-(self.layerNum-1)*20-4)
    --     self.bgLayer:addChild(subTabBtn)
    -- end

    -- 顶部防止点穿的遮挡
    local function nilFunc()
    end
    local topTouchBlock = G_addScale9Sp(self.bgLayer, ccp(G_SW/2,G_SH), "BlackAlphaBg.png", CCRect(10,10,1,1), CCSizeMake(G_SW,180), {anchorCcp=ccp(0.5, 1), layerNum=self.layerNum,touchNum=4, callFun=nilFunc, chilNum=1, opacity=0} )

    self.botTouchBlock = G_addScale9Sp(self.bgLayer, ccp(G_SW/2,105), "BlackAlphaBg.png", CCRect(10,10,1,1), CCSizeMake(G_SW,180), {anchorCcp=ccp(0.5, 1), layerNum=self.layerNum,touchNum=4, callFun=nilFunc, chilNum=1, opacity=0} )

    if self.closeBtn then
        self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-5)
    end

    self.crystalBg = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 10, 10),function()end)
    self.crystalBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-20-20-20-113*2,70))
    self.crystalBg:setAnchorPoint(ccp(0,0.5))
    self.crystalBg:setPosition(ccp(20,G_VisibleSizeHeight-85-40))
    self.crystalBg:setOpacity(0)
    self.bgLayer:addChild(self.crystalBg,2)

    local propNum=accessoryVoApi:getShopPropNum()
    local crystalTypeNum = 0
    if(accessoryCfg.unLockPart<5)then
        crystalTypeNum=1
    elseif(accessoryCfg.unLockPart<7)then
        crystalTypeNum=2
    else
        crystalTypeNum=3
    end
    for i=1,crystalTypeNum do
        local numStr
        local iconName
        local lbTag
        if(i==1)then
            numStr=FormatNumber(propNum["p8"])
            iconName="accessoryP8_1.png"
            lbTag=108
        elseif(i==2)then
            numStr=FormatNumber(propNum["p9"])
            iconName="accessoryP9_1.png"
            lbTag=109
        else
            numStr=FormatNumber(propNum["p10"])
            iconName="accessoryP10_1.png"
            lbTag=110
        end
        local icon=CCSprite:createWithSpriteFrameName(iconName)
        icon:setScale(45/icon:getContentSize().width)
        icon:setAnchorPoint(ccp(0,0.5))
        icon:setPosition(ccp(-2+115*(i-1),self.crystalBg:getContentSize().height/2))
        self.crystalBg:addChild(icon)
        local propLb=GetTTFLabel(numStr,23)
        propLb:setAnchorPoint(ccp(0,0.5))
        propLb:setPosition(ccp(icon:getPositionX()+48,self.crystalBg:getContentSize().height/2))
        propLb:setTag(lbTag)
        self.crystalBg:addChild(propLb)
    end

    local function onBulkSale(tag,object)
        PlayEffect(audioCfg.mouseClick)
        self:bulkSale()
    end
    
    local textSize = 25
    local bulkLbSize = 25
    if platCfg.platCfgBMImage[G_curPlatName()]~=nil then
        textSize=20
        bulkLbSize =20
    end
    if G_getCurChoseLanguage() =="fr" then
        bulkLbSize =20
    end
    self.bulkSaleItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",onBulkSale,nil,getlocal("bulksale"),bulkLbSize)
    self.bulkSaleItem:setAnchorPoint(ccp(0.5,0.5))
    self.bulkSaleItem:setScale(0.7)
    self.bulkSaleItem:setPosition(ccp(G_VisibleSizeWidth-75,G_VisibleSizeHeight-85-40))
    local bulkSaleBtn=CCMenu:createWithItem(self.bulkSaleItem)
    bulkSaleBtn:setPosition(ccp(0,0))
    bulkSaleBtn:setTouchPriority(-(self.layerNum-1)*20-5)
    self.bgLayer:addChild(bulkSaleBtn)

    -- self.bulkSaleDesc=GetTTFLabelWrap(getlocal("accessory_bulksale_desc"),25,CCSizeMake(self.bgLayer:getContentSize().width-100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    -- self.bulkSaleDesc:setPosition(self.bgLayer:getContentSize().width/2,60)
    -- self.bgLayer:addChild(self.bulkSaleDesc)

    local function onBulkCompose(tag,object)
        PlayEffect(audioCfg.mouseClick)
        self:bulkCompose()
    end
    self.bulkComposeItem=GetButtonItem("BigBtnBlue.png","BigBtnBlue_Down.png","BigBtnBlue_Down.png",onBulkCompose,nil,getlocal("accessory_bulkcompose"),textSize)
    self.bulkComposeItem:setAnchorPoint(ccp(0.5,0.5))
    self.bulkComposeItem:setPosition(ccp(G_VisibleSizeWidth/2,130))
    self.bulkComposeItem:setScale(0.8)
    local bulkComposeBtn=CCMenu:createWithItem(self.bulkComposeItem)
    bulkComposeBtn:setAnchorPoint(ccp(0.5,0.5))
    bulkComposeBtn:setPosition(ccp(0,0))
    bulkComposeBtn:setTouchPriority(-(self.layerNum-1)*20-5)
    self.bgLayer:addChild(bulkComposeBtn)

    local function onFilt(tag,object)
        PlayEffect(audioCfg.mouseClick)
        local function selectCallBack(typeTb)
            if self.curTab==1 then
                self.aFiltType = G_clone(typeTb)
            elseif self.curTab==2 then
                self.fFiltType = G_clone(typeTb)
            end
            self:filtProcess(self.curTab,true)
        end
        local filtType = nil
        local bagData = nil
        if self.curTab==1 then
            bagData = self.aData
            filtType = self.aFiltType
        else
            bagData = self.fData
            filtType = self.fFiltType
        end
        accessoryVoApi:showFiltSelectTypeDialog(self.layerNum+1,selectCallBack,self.curTab,bagData,filtType)
    end
    self.filtItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",onFilt,nil,getlocal("accessory_filt_btn"),textSize)
    self.filtItem:setAnchorPoint(ccp(0.5,0.5))
    self.filtItem:setScale(0.7)
    self.filtItem:setPosition(ccp(G_VisibleSizeWidth-210,G_VisibleSizeHeight-85-40))
    local filtBtn=CCMenu:createWithItem(self.filtItem)
    filtBtn:setAnchorPoint(ccp(0.5,0.5))
    filtBtn:setPosition(ccp(0,0))
    filtBtn:setTouchPriority(-(self.layerNum-1)*20-5)
    self.bgLayer:addChild(filtBtn)
end

function accessoryBagDialog:switchSubTab(type,isEffect)
    if isEffect==false then
    else
        PlayEffect(audioCfg.mouseClick)
    end
    for k,v in pairs(self.subTabs) do
        if k==type then
            v:setEnabled(false)
            self.curTab=type
            local label = tolua.cast(v:getChildByTag(31),"CCLabelTTF") 
            if label then
                label:setColor(ccc3(283,247,255))
            end
        else
            v:setEnabled(true)
            local label = tolua.cast(v:getChildByTag(31),"CCLabelTTF") 
            if label then
                label:setColor(ccc3(112,148,163))
            end
        end
    end
    self.botTouchBlock:setPositionY(105)
    if(type==1)then
        if(self.tv1==nil)then
            self:initABag()
        end
        self.tv1:setPosition(ccp(20,105))
        self.tv1:setVisible(true)
        if(self.tv2~=nil)then
            self.tv2:setPosition(ccp(999333,0))
            self.tv2:setVisible(false)
        end
        if(self.tv3~=nil)then
            self.tv3:setPositionX(999333)
            self.tv3:setVisible(false)
        end
        -- if(self.tabShop)then
        --     self.tabShop:setVisible(false)
        -- end
        self.filtItem:setPositionX(G_VisibleSizeWidth-210)
        self.filtItem:setVisible(true)
        self.bulkComposeItem:setPositionX(999333)
        self.bulkComposeItem:setVisible(false)
        self.bulkSaleItem:setPositionX(G_VisibleSizeWidth-75)
        self.bulkSaleItem:setVisible(true)

        self.crystalBg:setPositionX(20)
        self.crystalBg:setVisible(true)

        self.panelLineBg:setContentSize(CCSizeMake(self.panelLineBg:getContentSize().width,G_VisibleSizeHeight-95-2-95-70))
        self.panelLineBg:setAnchorPoint(ccp(0.5,1))
        self.panelLineBg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-95-70))
    
        if self.countBgA then
            self.countBgA:setVisible(true)
        end
        if self.countBgF then
            self.countBgF:setVisible(false)
        end
    elseif(type==2)then
        if(self.tv2==nil)then
            self:initFBag()
        end
        self.tv2:setPosition(ccp(20,175))
        self.tv2:setVisible(true)
        self.tv1:setPosition(ccp(999333,0))
        self.tv1:setVisible(false)
        if(self.tv3~=nil)then
            self.tv3:setPositionX(999333)
            self.tv3:setVisible(false)
        end

        self.botTouchBlock:setPositionY(175)

        self.filtItem:setPositionX(G_VisibleSizeWidth-210)
        self.filtItem:setVisible(true)
        self.bulkComposeItem:setPositionX(G_VisibleSizeWidth/2)
        self.bulkComposeItem:setVisible(true)
        self.bulkSaleItem:setPositionX(G_VisibleSizeWidth-75)
        self.bulkSaleItem:setVisible(true)

        self.crystalBg:setPositionX(20)
        self.crystalBg:setVisible(true)

        self.panelLineBg:setContentSize(CCSizeMake(self.panelLineBg:getContentSize().width,G_VisibleSizeHeight-95-2-95-70-70))
        self.panelLineBg:setAnchorPoint(ccp(0.5,1))
        self.panelLineBg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-95-70))
        
        if self.countBgA then
            self.countBgA:setVisible(false)
        end
        if self.countBgF then
            self.countBgF:setVisible(true)
        end
    elseif(type==3)then
        if(self.tv3==nil)then
            self:initPBag()
        end
        self.tv3:setPosition(ccp(20,105))
        self.tv3:setVisible(true)
        self.tv1:setPosition(ccp(999333,0))
        self.tv1:setVisible(false)
        if(self.tv2~=nil)then
            self.tv2:setPosition(ccp(999333,0))
            self.tv2:setVisible(false)
        end

        self.filtItem:setPositionX(999333)
        self.filtItem:setVisible(false)
        self.bulkComposeItem:setPositionX(999333)
        self.bulkComposeItem:setVisible(false)
        self.bulkSaleItem:setPositionX(999333)
        self.bulkSaleItem:setVisible(false)

        self.crystalBg:setPositionX(999333)
        self.crystalBg:setVisible(false)

        self.panelLineBg:setContentSize(CCSizeMake(self.panelLineBg:getContentSize().width,G_VisibleSizeHeight-95-2-95))
        self.panelLineBg:setAnchorPoint(ccp(0.5,1))
        self.panelLineBg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-95))
        
        if self.countBgA then
            self.countBgA:setVisible(false)
        end
        if self.countBgF then
            self.countBgF:setVisible(false)
        end
    end
    
    if self.curTab==1 then
        self.aFiltType={}
        self:filtProcess(1)
    elseif self.curTab==2 then
        self.fFiltType={}
        self:filtProcess(2)
    end
end

function accessoryBagDialog:initABag()
    self.aData=accessoryVoApi:getAccessoryBag()
    if(self.aData==nil)then
        self.aData={}
    end
    local allACount = SizeOfTable(self.aData)
    self:processAccessoryData()
    self.aFiltData = self.aData
    self.aCount = SizeOfTable(self.aFiltData)
    
    -- local tmp=SizeOfTable(self.aData)
    -- for i=tmp+1,accessoryCfg.aCapacity do
    --     self.aData[i]=nil
    -- end
    local function callBack(...)
        return self:eventHandler1(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv1=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-40,G_VisibleSizeHeight-95-2-95-70-20),nil)
    self.tv1:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.bgLayer:addChild(self.tv1,1)
    self.tv1:setMaxDisToBottomOrTop(100)

    self.countBgA = CCSprite:createWithSpriteFrameName("acc_bag_used_bg.png")
    self.countBgA:setAnchorPoint(ccp(1,0))
    self.countBgA:setPosition(ccp(G_VisibleSizeWidth,150))
    self.bgLayer:addChild(self.countBgA,10)

    local countNumLbA = GetTTFLabel(allACount.."/"..accessoryCfg.aCapacity,20)
    countNumLbA:setPosition(getCenterPoint(self.countBgA))
    countNumLbA:setTag(101)
    self.countBgA:addChild(countNumLbA)
end

function accessoryBagDialog:eventHandler1(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.aCount
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        tmpSize=CCSizeMake(self.bgLayer:getContentSize().width-40,150)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellWidth = self.bgLayer:getContentSize().width-40
        local cellHeight = 150

        local tmpData=self.aFiltData[idx+1]
        if(tmpData~=nil)then

            local function onClickAccessory(object,fn,tag)
                if self.tv1:getIsScrolled()==true then
                    do return end
                end
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                self:showEquipAndSell(tag)
            end

            local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("newUI_task_item_bg.png",CCRect(25, 25, 5, 5),onClickAccessory)
            backSprie:setContentSize(CCSizeMake(cellWidth-10,cellHeight-6))
            backSprie:ignoreAnchorPointForPosition(false)
            backSprie:setAnchorPoint(ccp(0.5,0.5))
            backSprie:setIsSallow(false)
            backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
            backSprie:setPosition(ccp(cellWidth/2,cellHeight/2))
            backSprie:setTag(1000+idx+1)
            cell:addChild(backSprie)

            local icon=accessoryVoApi:getAccessoryIcon(tmpData.type,100,100,function()end)
            icon:setAnchorPoint(ccp(0.5,0.5))
            icon:setPosition(ccp(70,cellHeight/2+7))
            cell:addChild(icon)

            local fontSize = 23
            if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
                fontSize = 20
            end

            local name=accessoryCfg.aCfg[tmpData.type].name
            local quality=accessoryCfg.aCfg[tmpData.type]["quality"]
            local part=accessoryCfg.aCfg[tmpData.type]["part"]
            local tank=accessoryCfg.aCfg[tmpData.type]["tankID"]
            local data = accessoryVoApi:getAccessoryByPart(tank,part)

            local nameLb = GetTTFLabel(getlocal(name),fontSize)
            nameLb:setAnchorPoint(ccp(0,1))
            nameLb:setPosition(ccp(icon:getPositionX()+50+10,icon:getPositionY()+50))
            nameLb:setColor(G_AccessoryColorTb[quality])
            cell:addChild(nameLb)

            local powerLb = GetTTFLabel("("..getlocal("alliance_boss_degree",{tmpData.power})..")",fontSize)
            powerLb:setAnchorPoint(ccp(0,0.5))
            powerLb:setPosition(ccp(nameLb:getPositionX()+nameLb:getContentSize().width+6,nameLb:getPositionY()-nameLb:getContentSize().height/2))
            cell:addChild(powerLb)

            local purifyNum = 0
            if tmpData.purifyGet then
                purifyNum = SizeOfTable(tmpData.purifyGet)
            end
            local purifyPosXTb = G_getIconSequencePosx(2,100/4,icon:getPositionX(),4)
            -- 显示精炼激活
            for k=1,4 do
                local picStr = "acc_purify_bg.png"
                if k<=purifyNum then
                    picStr = "acc_purify_bar.png"
                end
                local purifySp = CCSprite:createWithSpriteFrameName(picStr)
                purifySp:setPosition(ccp(purifyPosXTb[k],20))
                cell:addChild(purifySp)
            end

            local cellLeftWidth = cellWidth-20-100-10
            local attPosXTb = G_getIconSequencePosx(2,cellLeftWidth/4,icon:getPositionX()+15+10+cellLeftWidth/2,4)
            -- 显示四项基础属性
            for k=1,4 do
                local attIcon
                if(k==1)then
                    attIcon=CCSprite:createWithSpriteFrameName(buffEffectCfg[100].icon)
                elseif(k==2)then
                    attIcon=CCSprite:createWithSpriteFrameName(buffEffectCfg[108].icon)
                elseif(k==3)then
                    attIcon=CCSprite:createWithSpriteFrameName(buffEffectCfg[201].icon)
                else
                    attIcon=CCSprite:createWithSpriteFrameName(buffEffectCfg[202].icon)
                end
                attIcon:setScale(40/attIcon:getContentSize().width)
                attIcon:setAnchorPoint(ccp(0.5,0.5))
                attIcon:setPosition(attPosXTb[k],55)
                cell:addChild(attIcon)

                local addValue = 0
                local attAdd = tmpData.attAdd[k]
                if attAdd and attAdd>0 then
                    addValue = attAdd
                end
                if accessoryCfg.attEffect[k]==1 then
                    addValue = addValue.."%"
                end
                -- 加成值
                local addValueLb = GetTTFLabelWrap("+"..addValue,fontSize-4,CCSizeMake(60,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                addValueLb:setAnchorPoint(ccp(0,0.5))
                addValueLb:setPosition(attIcon:getPositionX()+20+5,attIcon:getPositionY())
                cell:addChild(addValueLb)
                if attAdd and attAdd>0 then
                    addValueLb:setColor(G_ColorGreenLine)
                else
                    addValueLb:setColor(G_ColorWhite)
                end
            end

            local rankTip=CCSprite:createWithSpriteFrameName("IconLevel.png")
            local rankLb=GetTTFLabel(tmpData.rank,30)
            rankLb:setPosition(ccp(rankTip:getContentSize().width/2,rankTip:getContentSize().height/2))
            rankTip:addChild(rankLb)
            rankTip:setScale(0.5)
            rankTip:setAnchorPoint(ccp(0,1))
            rankTip:setPosition(ccp(0,icon:getContentSize().height))
            icon:addChild(rankTip)

            local lvLb=GetTTFLabel("Lv. "..tmpData.lv,15)
            lvLb:setAnchorPoint(ccp(1,0))
            lvLb:setPosition(ccp(icon:getContentSize().width-10,5))
            icon:addChild(lvLb)
            
            local showBtnFlag = false
            if data == nil then
                showBtnFlag = true
            elseif data then
                local equipQuality = tonumber(data:getConfigData("quality"))
                if quality > equipQuality then
                    showBtnFlag = true
                end
            end

            if showBtnFlag == true then
                local function touchClick()
                end
                local wareIcon=LuaCCScale9Sprite:createWithSpriteFrameName("NumBg.png",CCRect(17, 17, 1, 1),touchClick)
                wareIcon:setAnchorPoint(ccp(1,1))
                wareIcon:setScale(0.5)
                -- local scale = icon:getScale()
                wareIcon:setPosition(ccp(icon:getContentSize().width-5,icon:getContentSize().height-5))
                icon:addChild(wareIcon)
                local partIcon = tolua.cast(icon:getChildByTag(66),"CCSprite")
                if partIcon then
                    partIcon:setVisible(false)
                end
            end
            
        end
        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then
    end
end

function accessoryBagDialog:initFBag()
    self.fData=accessoryVoApi:getFragmentBag()
    if(self.fData==nil)then
        self.fData={}
    end
    local allFCount = SizeOfTable(self.fData)
    self.fFiltData = self.fData
    self.fCount = SizeOfTable(self.fFiltData)
    
    -- local tmp=SizeOfTable(self.fData)
    -- for i=tmp+1,accessoryCfg.fCapacity do
    --     self.fData[i]=nil
    -- end
    local function callBack(...)
        return self:eventHandler2(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv2=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-50,G_VisibleSizeHeight-95-2-95-70-20-70),nil)
    self.tv2:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.bgLayer:addChild(self.tv2,1)
    self.tv2:setMaxDisToBottomOrTop(100)

    self.countBgF = CCSprite:createWithSpriteFrameName("acc_bag_used_bg.png")
    self.countBgF:setAnchorPoint(ccp(1,0))
    self.countBgF:setPosition(ccp(G_VisibleSizeWidth,150))
    self.bgLayer:addChild(self.countBgF,10)

    local countNumLbF = GetTTFLabel(allFCount.."/"..accessoryCfg.fCapacity,20)
    countNumLbF:setPosition(getCenterPoint(self.countBgF))
    countNumLbF:setTag(101)
    self.countBgF:addChild(countNumLbF)
end

function accessoryBagDialog:eventHandler2(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.fCount
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        tmpSize=CCSizeMake(self.bgLayer:getContentSize().width-40,150)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellWidth = self.bgLayer:getContentSize().width-40
        local cellHeight = 150

        local tmpData=self.fFiltData[idx+1]
        if(tmpData~=nil)then

            local fCfg = accessoryCfg.fragmentCfg[tmpData.id]

            local function onClickF0(object,fn,tag)
                if self.tv2:getIsScrolled()==true then
                    do return end
                end
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("accessory_f0_desc"),30)
            end
            local function onClickFragment(object,fn,tag)
                if self.tv2:getIsScrolled()==true then
                    do return end
                end
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                self:showComposeAndSell(tag)
            end

            local backSprie
            if(tmpData:getConfigData("output")=="")then
                backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("newUI_task_item_bg.png",CCRect(25, 25, 5, 5),onClickF0)
            else
                backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("newUI_task_item_bg.png",CCRect(25, 25, 5, 5),onClickFragment)
            end
            backSprie:setContentSize(CCSizeMake(cellWidth-10,cellHeight-6))
            backSprie:ignoreAnchorPointForPosition(false)
            backSprie:setAnchorPoint(ccp(0.5,0.5))
            backSprie:setIsSallow(false)
            backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
            backSprie:setPosition(ccp(cellWidth/2,cellHeight/2))
            backSprie:setTag(2000+idx+1)
            cell:addChild(backSprie)

            local icon=accessoryVoApi:getFragmentIcon(tmpData.id,100,100,function()end)
            icon:setAnchorPoint(ccp(0.5,0.5))
            icon:setPosition(ccp(70,cellHeight/2))
            cell:addChild(icon)

            local fontSize = 22
            if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
                fontSize = 20
            end

            local nameLb = GetTTFLabel(getlocal(fCfg.name),fontSize)
            nameLb:setAnchorPoint(ccp(0,1))
            nameLb:setPosition(ccp(icon:getPositionX()+50+10,icon:getPositionY()+50))
            cell:addChild(nameLb)

            if fCfg.fid=="f0" then
                local numLb=GetTTFLabel("x"..tmpData.num,fontSize)
                numLb:setAnchorPoint(ccp(1,0))
                numLb:setPosition(ccp(icon:getPositionX()+50-7,icon:getPositionY()-50+3))
                cell:addChild(numLb)
            end

            local descStr = ""
            local color = G_ColorWhite
            if fCfg.fid=="f0" then
                descStr = getlocal(fCfg.desc)
            elseif fCfg.composeNum then 
                descStr = getlocal("superEquip_infoOwn",{tmpData.num.."/"..fCfg.composeNum})
                if tmpData.num>=fCfg.composeNum then
                    color = ccc3(75,226,125)
                else
                    color = ccc3(249,78,65)
                end
            end
            local descLb = GetTTFLabelWrap(descStr,fontSize,CCSizeMake(cellWidth-40-100-10,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
            descLb:setAnchorPoint(ccp(0,0))
            descLb:setPosition(ccp(icon:getPositionX()+50+10,icon:getPositionY()-40))
            descLb:setColor(color)
            cell:addChild(descLb)

            -- 红点提示
            local showRedPointFlag = false
            local redPoint = G_addSp(cell, ccp(cellWidth-45, cellHeight/2 + 15), "NumBg.png", {anchorCcp=ccp(0, 0), childNum=2, scale=0.7})

            -- if fCfg.fid~="f0" and fCfg.quality<4 and tmpData.num>=fCfg.composeNum then
            if fCfg.fid~="f0" and tmpData.num>=fCfg.composeNum then
                local str
                if fCfg.quality<4 then
                    showRedPointFlag = true
                    str = getlocal("accessory_bag_can_compose")
                else
                    str = getlocal("accessory_bag_can_evolution")
                end
                local canComposeLb = GetTTFLabelWrap(str,fontSize+3,CCSizeMake(200,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentCenter)
                canComposeLb:setAnchorPoint(ccp(1,0.5))
                canComposeLb:setPosition(ccp(cellWidth-50,cellHeight/2))
                canComposeLb:setColor(ccc3(75,226,125))
                cell:addChild(canComposeLb, 1)
            end
            redPoint:setVisible(showRedPointFlag)

        end
        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded" then
    end
end

function accessoryBagDialog:showEquipAndSell(tag)
    local index=tag-1000
    local aVo=self.aFiltData[index]
    --验证一下,防止点击过快， 还没刷新就继续点击造成的数据不一致
    -- local checkVo=accessoryVoApi:getAccessoryBag()[index]
    -- if(checkVo==nil or aVo.id~=checkVo.id)then
    --     do return end
    -- end

    accessoryVoApi:showSmallDialog(self.layerNum+1,1,aVo,self,nil,nil,1)
end

function accessoryBagDialog:showComposeAndSell(tag)
    local index=tag-2000
    local fVo=self.fFiltData[index]
    --验证一下,防止点击过快， 还没刷新就继续点击造成的数据不一致
    -- local checkVo=accessoryVoApi:getFragmentBag()[index]
    -- if(checkVo==nil or fVo.id~=checkVo.id)then
    --     do return end
    -- end
    accessoryVoApi:showSmallDialog(self.layerNum+1,2,fVo,self,nil,nil,1)
end

function accessoryBagDialog:bulkSale()
    accessoryVoApi:showBulkSaleDialog(self.curTab,self.layerNum+1)
end

function accessoryBagDialog:bulkCompose()
    local function onConfirm()
        local function callBack()
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("accessory_composeSuccess"),30)
        end
        local result=accessoryVoApi:bulkCompose();
        if(result>0)then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("accessory_bulkcomposeError"..result),30)
        end
    end
    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("accessory_bulkcomposeDesc"),nil,self.layerNum+1)
end

function accessoryBagDialog:initPBag()
    self.pData={}
    for pid,num in pairs(accessoryVoApi:getPropNums()) do
        if(num>0)then
            table.insert(self.pData,{id=pid,num=num})
        end
    end 

    self.pCount = SizeOfTable(self.pData)
    local function sortFunc(a,b)
        return accessoryCfg.propCfg[a.id].index<accessoryCfg.propCfg[b.id].index
    end
    table.sort(self.pData,sortFunc)
    local function callBack(...)
        return self:eventHandler3(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv3=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-40,G_VisibleSizeHeight-95-2-95-20),nil)
    self.tv3:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    self.bgLayer:addChild(self.tv3,1)
    self.tv3:setMaxDisToBottomOrTop(100)
end

function accessoryBagDialog:eventHandler3(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.pCount
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(self.bgLayer:getContentSize().width-40,150)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
            
        local cellWidth = self.bgLayer:getContentSize().width-40
        local cellHeight = 150

        local tmpData=self.pData[idx+1]
        if(tmpData~=nil)then
                
            local pCfg = accessoryCfg.propCfg[tmpData.id]

            local function onClickProp(object,fn,tag)
                if self.tv3:getIsScrolled()==true then
                    do return end
                end
                if G_checkClickEnable()==false then
                    do return end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                self:showPropDialog(tag)
            end

            local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("newUI_task_item_bg.png",CCRect(25, 25, 5, 5),onClickProp)
            backSprie:setContentSize(CCSizeMake(cellWidth-10,cellHeight-6))
            backSprie:ignoreAnchorPointForPosition(false)
            backSprie:setAnchorPoint(ccp(0.5,0.5))
            backSprie:setIsSallow(false)
            backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
            backSprie:setPosition(ccp(cellWidth/2,cellHeight/2))
            backSprie:setTag(3000+idx+1)
            cell:addChild(backSprie)
            if pCfg.iconBg ~= nil then
                local iconBg=LuaCCSprite:createWithSpriteFrameName(pCfg.iconBg,function()end)
                iconBg:setAnchorPoint(ccp(0.5,0.5))
                iconBg:setPosition(ccp(70,cellHeight/2))
                cell:addChild(iconBg)
            end

            local icon=LuaCCSprite:createWithSpriteFrameName(pCfg.icon,function()end)
            icon:setAnchorPoint(ccp(0.5,0.5))
            icon:setPosition(ccp(70,cellHeight/2))
            cell:addChild(icon,2)

            local fontSize = 22
            if G_isLongLanguage() then
                fontSize = 18
            end

            local nameLb = GetTTFLabel(getlocal(pCfg.name),fontSize)
            nameLb:setAnchorPoint(ccp(0,1))
            nameLb:setPosition(ccp(icon:getPositionX()+50+10,icon:getPositionY()+50))
            cell:addChild(nameLb)

            local numLb=GetTTFLabel("x"..FormatNumber(tmpData.num),fontSize)
            numLb:setAnchorPoint(ccp(1,0))
            if(tmpData.id=="p11")then
                if(tmpData.num>=accessoryCfg.change.use[tmpData.id])then
                    numLb:setColor(G_ColorEquipGreen)
                else
                    numLb:setColor(G_ColorRedFlower)
                end
            end
            numLb:setPosition(ccp(icon:getPositionX()+icon:getContentSize().width/2-7,icon:getPositionY()-icon:getContentSize().height/2+3))
            cell:addChild(numLb, 3)

            local descLb = GetTTFLabelWrap(getlocal(pCfg.desc),fontSize,CCSizeMake(cellWidth-40-100-10,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
            descLb:setAnchorPoint(ccp(0,0))
            descLb:setPosition(ccp(icon:getPositionX()+50+10,icon:getPositionY()-50))
            cell:addChild(descLb)
        end
        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then
    end
end

function accessoryBagDialog:showPropDialog(tag)
    local index=tag-3000
    local prop=self.pData[index]
    --验证一下,防止点击过快， 还没刷新就继续点击造成的数据不一致
    local propID=prop.id
    local propNum=accessoryVoApi:getPropNums()[propID]
    if(propNum==nil or propNum~=prop.num)then
        do return end
    end
    accessoryVoApi:showSmallDialog(self.layerNum+1,3,prop,self,nil,nil,1)
end

function accessoryBagDialog:initTableView()
   
end

function accessoryBagDialog:tick()
    
end

function accessoryBagDialog:filtProcess(aType,isRefresh)
    local typeTb = nil
    local allData = nil
    local allCfg = nil
    local filtData = {}
    
    if aType==1 then
        typeTb = self.aFiltType
        allData = self.aData
        allCfg = accessoryCfg.aCfg
    elseif aType==2 then
        typeTb = self.fFiltType
        allData = self.fData
        allCfg = accessoryCfg.fragmentCfg
    end
    local cfg = nil
    local key = nil
    if SizeOfTable(typeTb)>0 then
        for k,v in pairs(allData) do
            key = aType==1 and v.type or v.id
            cfg = allCfg[key]
            if cfg and cfg.quality and typeTb[cfg.quality]==true then
                table.insert(filtData,v)
            end
        end
    else
        filtData = allData
    end
    if aType==1 then
        self.aFiltData = G_clone(filtData)
        self.aCount = SizeOfTable(self.aFiltData)
        if self.tv1 then
            if isRefresh==true then
                self.tv1:reloadData()
            else
                local recordPoint = self.tv1:getRecordPoint()
                self.tv1:reloadData()
                self.tv1:recoverToRecordPoint(recordPoint)
            end
        end
    elseif aType==2 then
        self.fFiltData = G_clone(filtData)
        self.fCount = SizeOfTable(self.fFiltData)
        if self.tv2 then
            if isRefresh==true then
                 self.tv2:reloadData()
            else
                local recordPoint = self.tv2:getRecordPoint()
                self.tv2:reloadData()
                self.tv2:recoverToRecordPoint(recordPoint)
            end
        end
    end
end

-- 统计配件数据，得到精炼和加成数据
function accessoryBagDialog:processAccessoryData()
     
    for k,v in pairs(self.aData) do
        -- 精炼激活数量
        self.aData[k].purifyGet = accessoryVoApi:getPurifyExtraAtt(v)
        -- 强度
        self.aData[k].power = v:getGS()
        -- 基础属性加成
        self.aData[k].attAdd = v:getAttWithSuccinct()
    end
end

-- 刷新顶部道具拥有数量
function accessoryBagDialog:refreshTopPropNum()
    local propNum=accessoryVoApi:getShopPropNum()
    local crystalTypeNum = 0
    if(accessoryCfg.unLockPart<5)then
        crystalTypeNum=1
    elseif(accessoryCfg.unLockPart<7)then
        crystalTypeNum=2
    else
        crystalTypeNum=3
    end
    for i=1,crystalTypeNum do
        local numStr
        local lbTag
        if(i==1)then
            numStr=FormatNumber(propNum["p8"])
            lbTag=108
        elseif(i==2)then
            numStr=FormatNumber(propNum["p9"])
            lbTag=109
        else
            numStr=FormatNumber(propNum["p10"])
            lbTag=110
        end
        local rLb = tolua.cast(self.crystalBg:getChildByTag(lbTag),"CCLabelTTF")
        if rLb then
            rLb:setString(numStr)
        end
    end
end

function accessoryBagDialog:dispose()
    eventDispatcher:removeEventListener("accessory.data.refresh",self.refreshListener)

    if G_isPressedPkg()==false then
		CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/accessoryImage.plist")
	    CCTextureCache:sharedTextureCache():removeTextureForKeyForce("public/accessoryImage.pvr.ccz")
	else
	end

    G_rp("boatImage/pressedPkg/accessoryNew/accessoryImage5")

    self.botTouchBlock=nil
    self.subTabs=nil
    self.curTab=nil
    self.aData=nil
    self.fData=nil
    self.pData=nil
    self.tv1=nil
    self.tv2=nil
    self.tv3=nil
    self.gridWidth=nil
    self.panelLineBg=nil
    self.redPointFrag=nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self.layerNum=nil
end
