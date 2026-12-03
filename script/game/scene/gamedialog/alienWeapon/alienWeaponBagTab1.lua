-- 武器仓库碎片列表
alienWeaponBagTab1={}

function alienWeaponBagTab1:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.bgLayer = nil
    self.parent = nil
    self.layerNum = nil
    
    self.tv = nil
    self.fragmentList = nil--显示的碎片列表
    return nc
end

function alienWeaponBagTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()--CCLayerColor:create(ccc4(255,0,0,100))--
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()

    return self.bgLayer
end

--设置对话框里的tableView
function alienWeaponBagTab1:initTableView()
    self.fragmentList=alienWeaponVoApi:getWeaponFragmentListForShow()
    if self.fragmentList and SizeOfTable(self.fragmentList)==0 then
        local noFragmentLb=GetTTFLabelWrap(getlocal("alienWeapon_noFragment"),35,CCSizeMake(G_VisibleSizeWidth - 80,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        noFragmentLb:setPosition(ccp(G_VisibleSizeWidth/2,(G_VisibleSizeHeight - 135)*2/3))
        self.bgLayer:addChild(noFragmentLb)
        noFragmentLb:setColor(G_ColorGray)
    end

    local function callBack(...)
       return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-10,self.bgLayer:getContentSize().height-300),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(30,130))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)

    local colorTb = {2,3,4,5}
    -- 批量分解的按钮
    local function severanceFunc()
        local strSize2 = 18
        if G_getCurChoseLanguage() =="cn" or G_getCurChoseLanguage() =="tw" or G_getCurChoseLanguage() =="ja" or G_getCurChoseLanguage() =="ko" then
            strSize2 =30
        end
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end

        local function sellBack(selectQualityList,closeFunc)
            local sellTb={}
            local products = {} -- 武器碎片分解产物
            for k,v in pairs(self.fragmentList) do
                local fCfg,weaponCfg = alienWeaponVoApi:getWeaponFragmentCfgById(v.id)

                if selectQualityList[weaponCfg.color] then
                    table.insert(sellTb,v)

                    local productCfg = alienWeaponCfg.resolveAlienWeaponFragment[weaponCfg.color]
                    for kk,vv in pairs(productCfg) do
                        if products[kk] == nil then
                            products[kk] = math.floor(tonumber(vv) * v.num)
                        else
                            products[kk] = products[kk] + math.floor(tonumber(vv) * v.num)
                        end
                    end

                end
            end

            if(#sellTb==0)then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("accessory_noFragmentTosell"),strSize2)
                do return end
            end
            local qualityTb={}
            for k,v in pairs(selectQualityList) do
                if v then
                    table.insert(qualityTb,k)
                end
            end

            local dataInfo={}
            local rewardItem=FormatItem({aw=products})
            dataInfo.reward=rewardItem

            local function decomposeFunc()
                local function refreshCalback()
                    if closeFunc then
                        closeFunc()
                    end
                    G_showRewardTip(rewardItem,true)
                    self:refresh()
                end
                alienWeaponVoApi:weaponResolve(qualityTb,refreshCalback)
            end
            local titleStr=getlocal("bulksale")
            local desStr=getlocal("activity_rechargeDouble_get")
            alienWeaponVoApi:showSellRewardDialog(self.layerNum+2,decomposeFunc,titleStr,desStr,dataInfo)
        
        end
        alienWeaponVoApi:showBulkSaleDialog(self.layerNum+1, sellBack, colorTb, getlocal("bulksale"))
        
    end

    local lbStr=getlocal("bulksale")

    local breakItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",severanceFunc,nil,lbStr,G_t8,11)
    breakItem:setAnchorPoint(ccp(0.5,0))

    local breakBtn=CCMenu:createWithItem(breakItem);
    breakBtn:setTouchPriority(-(self.layerNum-1)*20-4);
    breakBtn:setPosition(ccp(G_VisibleSizeWidth/2+200,35))
    self.bgLayer:addChild(breakBtn,2)
    
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function alienWeaponBagTab1:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        if SizeOfTable(self.fragmentList) > 0 then
            return math.ceil(SizeOfTable(self.fragmentList)/3)
        end
        return 0
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(self.bgLayer:getContentSize().width-40,250)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local fragVo
        local fIndex
        local bgWidth = (self.bgLayer:getContentSize().width-40 - 20)/3--（总显示宽度 - 左右两边预留的宽度）/显示总个数=每个框占的宽度
        local bgStartX
        for i=1,3 do
            fIndex = idx * 3 + i
            bgStartX = 10 + bgWidth/2 + (i - 1) * bgWidth
            if fIndex <= SizeOfTable(self.fragmentList) then
                fragVo = self.fragmentList[fIndex]
                if fragVo then
                    local function clickFragIcon(fTag)
                        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                            if G_checkClickEnable()==false then
                                do
                                    return
                                end
                            else
                                base.setWaitTime=G_getCurDeviceMillTime()
                            end
                            alienWeaponVoApi:showFragmentSmallDialog(fTag,self.layerNum+1,self)
                        end 
                    end

                    local fragIcon = alienWeaponVoApi:getWeaponFragmentIcon(fragVo.id,clickFragIcon)
                    if fragIcon then
                        fragIcon:setTouchPriority(((-(self.layerNum-1)*20-2)))
                        fragIcon:setAnchorPoint(ccp(0.5,0))
                        fragIcon:setPosition(ccp(bgStartX,10))
                        cell:addChild(fragIcon)
                    end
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

function alienWeaponBagTab1:refresh()
    if self then
        self.fragmentList=alienWeaponVoApi:getWeaponFragmentListForShow()
        if self.fragmentList and SizeOfTable(self.fragmentList)==0 then
            local noFragmentLb=GetTTFLabelWrap(getlocal("alienWeapon_noFragment"),35,CCSizeMake(G_VisibleSizeWidth - 80,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            noFragmentLb:setPosition(ccp(G_VisibleSizeWidth/2,(G_VisibleSizeHeight - 135)*2/3))
            self.bgLayer:addChild(noFragmentLb)
            noFragmentLb:setColor(G_ColorGray)
        end
        if self.tv then
            self.tv:reloadData()
        end
    end
end

function alienWeaponBagTab1:dispose()
    self.bgLayer = nil
    self.parent = nil
    self.layerNum = nil
    
    self.tv = nil
    self.fragmentList = nil--显示的碎片列表
end


