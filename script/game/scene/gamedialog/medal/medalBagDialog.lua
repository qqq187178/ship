--指挥官勋章背包面板
medalBagDialog=commonDialog:new()

function medalBagDialog:new(firstPage)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.singNum = 4--1行显示的图标数量
    self.iconSize = 140
    self.cellHeight = 130
    self.selectedTabIndex = firstPage--初始打开哪个页签
    self.showData = nil
    self.bulkSaleBtn = nil
    return nc
end

function medalBagDialog:resetTab()
    local index=0
    for k,v in pairs(self.allTabs) do
        local  tabBtnItem=v

        if index==0 then
            tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+20,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
        elseif index==1 then
            tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+24+tabBtnItem:getContentSize().width,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
        elseif index==2 then
            tabBtnItem:setPosition(521,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
        end

        if index==self.selectedTabIndex then
            tabBtnItem:setEnabled(false)
        end
        index=index+1
    end
end

function medalBagDialog:initShowData()
    if self.selectedTabIndex == 0 then
        self.showData = medalVoApi:getMedalsForBag()
    elseif self.selectedTabIndex == 1 then
        self.showData = medalVoApi:getMedalFragmentForBag()
    else
        self.showData = medalVoApi:getMedalPropForBag()
    end
end

function medalBagDialog:tabClick(idx)
    for k,v in pairs(self.allTabs) do
        if v:getTag()==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
        else
            v:setEnabled(true)
        end
    end
    self:update()
end

function medalBagDialog:doUserHandler()
end

--设置对话框里的tableView
function medalBagDialog:initTableView()
    self.panelLineBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-40,G_VisibleSizeHeight-95))
    self.panelLineBg:setAnchorPoint(ccp(0,0))
    self.panelLineBg:setPosition(ccp(20,20))
    local function refreshListener(event,data)
        self:update()
    end
    self.refreshListener=refreshListener
    eventDispatcher:addEventListener("medal.data.refresh",refreshListener)

    local function onBulkSale(tag,object)
        PlayEffect(audioCfg.mouseClick)
        medalVoApi:showBulkSaleDialog(self.layerNum+1)
    end

    local bulkSaleItem=GetButtonItem("BtnRecharge.png","BtnRecharge_Down.png","BtnRecharge_Down.png",onBulkSale,nil,getlocal("bulksale"),25)
    bulkSaleItem:setAnchorPoint(ccp(0.5,0.5))
    self.bulkSaleBtn=CCMenu:createWithItem(bulkSaleItem)
    self.bulkSaleBtn:setAnchorPoint(ccp(0.5,0.5))
    self.bulkSaleBtn:setPosition(-300,70)
    self.bulkSaleBtn:setTouchPriority(-(self.layerNum-1)*20-3)
    self.bgLayer:addChild(self.bulkSaleBtn)

    self:update()
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function medalBagDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        local num=0
        if self.showData then
            num = math.ceil(SizeOfTable(self.showData)/self.singNum)
        end
        return num
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(G_VisibleSizeWidth-40,self.cellHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        if self.selectedTabIndex==0 then
            self:showMedal(cell,idx)
        elseif self.selectedTabIndex==1 then
            self:showMedalFragment(cell,idx)
        elseif self.selectedTabIndex==2 then
            self:showMedalProp(cell,idx)
        end
        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then
       
    elseif fn=="ccScrollEnable" then
        if newGuidMgr:isNewGuiding()==true then
            return 0
        else
            return 1
        end
    end
end

function medalBagDialog:showMedal(cell,idx)
    if self.showData then
        local startIndex = idx * self.singNum + 1
        local iconX = ((G_VisibleSizeWidth-40) - (self.iconSize * self.singNum))/2 + self.iconSize/2
        local iconY = self.cellHeight/2
        local function showInfoHandler(tag)
            if self.tv and self.tv:getIsScrolled()==true then
                do return end
            end
            local medalId = self.showData[tag]
            if medalId then
                medalVoApi:showMedalInfoDialog(medalId,self.layerNum+1)
            end
        end
        for i=startIndex,startIndex+self.singNum-1 do
            local medalId = self.showData[i]
            if medalId then
                local medalIcon = medalVoApi:getMedalIcon(medalId,showInfoHandler,nil,true,true)
                if medalIcon then
                    medalIcon:setTouchPriority(-(self.layerNum-1)*20-2)
                    medalIcon:setAnchorPoint(ccp(0.5,0.5))
                    medalIcon:setPosition(ccp(iconX,iconY))
                    cell:addChild(medalIcon)
                    medalIcon:setTag(i)
                end
                iconX = iconX + self.iconSize
            end
        end
    end
end

function medalBagDialog:showMedalFragment(cell,idx)
    if self.showData then
        local startIndex = idx * self.singNum + 1
        local iconX = ((G_VisibleSizeWidth-40) - (self.iconSize * self.singNum))/2 + self.iconSize/2
        local iconY = self.cellHeight/2
        local function showInfoHandler(tag)
            if self.tv and self.tv:getIsScrolled()==true then
                do return end
            end
            local fragmentId = self.showData[tag]
            if fragmentId then
                medalVoApi:showMedalFragmentSmallDialog(fragmentId,self.layerNum+1)
            end
        end
        for i=startIndex,startIndex+self.singNum-1 do
            local fragmentId = self.showData[i]
            if fragmentId then
                local fragmentIcon = medalVoApi:getMedalFragmentIcon(fragmentId,true,showInfoHandler)
                if fragmentIcon then
                    fragmentIcon:setTouchPriority(-(self.layerNum-1)*20-2)
                    fragmentIcon:setAnchorPoint(ccp(0.5,0.5))
                    fragmentIcon:setPosition(ccp(iconX,iconY))
                    cell:addChild(fragmentIcon)
                    fragmentIcon:setTag(i)
                end
                iconX = iconX + self.iconSize
            end
        end
    end
end

function medalBagDialog:showMedalProp(cell,idx)
    local function callFun()
        self:update()
    end
    if self.showData then
        local startIndex = idx * self.singNum + 1
        local iconX = ((G_VisibleSizeWidth-40) - (self.iconSize * self.singNum))/2 + self.iconSize/2
        local iconY = self.cellHeight/2
        local function showInfoHandler(tag)
            if self.tv and self.tv:getIsScrolled()==true then
                do return end
            end
            local propId = self.showData[tag]
            if propId then
                local eType=string.sub(propId,1,3)
                if eType=="box" then
                    G_showSirenUseItemPanel(self.layerNum+3, propId, callFun)
                elseif eType=="key" then
                    local item = medalVoApi:getPropItemFormat(propId)
                    local rd=FormatItem(item)[1]
                    rd.desc=getlocal(rd.desc)
                    propInfoDialog:create(sceneGame,rd,self.layerNum+2,true)
                else
                    require "luascript/script/game/scene/gamedialog/medal/medalExpSDialog"
                    medalExpSDialog:init(propId,self.layerNum+1)
                end
            end
        end
        for i=startIndex,startIndex+self.singNum-1 do
            local propId = self.showData[i]
            if propId then
                local propIcon
                local item = medalVoApi:getPropItemFormat(propId)
                if item then
                    item = FormatItem(item)[1]
                    local pType=string.sub(item.key,1,3)
                    if item.eType == "mp" then
                        propIcon = G_getItemIcon(item,100,true,self.layerNum,nil,nil,nil,nil,nil,true)
                    elseif pType=="box" then
                        bkgImg=item.iconbg
                        propIcon = medalVoApi:getMedalPropIcon(propId,true,nil,bkgImg)
                        local btnTb={{name=getlocal("use"),tag=i,callback=showInfoHandler}}
                        G_showMedalDetail(propId, propIcon, btnTb, self.layerNum+5)
                    elseif pType=="key" then
                        bkgImg=item.iconbg
                        propIcon = medalVoApi:getMedalPropIcon(propId,true,showInfoHandler,bkgImg)
                    else
                        propIcon = medalVoApi:getMedalPropIcon(propId,true,showInfoHandler)
                    end
                end
                if propIcon then
                    propIcon:setTouchPriority(-(self.layerNum-1)*20-2)
                    propIcon:setAnchorPoint(ccp(0.5,0.5))
                    propIcon:setPosition(ccp(iconX,iconY))
                    cell:addChild(propIcon)
                    propIcon:setTag(i)
                end
                iconX = iconX + self.iconSize
            end
        end
    end
end

function medalBagDialog:update()
    self:initShowData()
    local tvY
    if self.selectedTabIndex == 1 and self.showData and SizeOfTable(self.showData) > 0 then
        tvY = 140
        self.bulkSaleBtn:setPositionX(G_VisibleSizeWidth*0.5)
    else
        tvY = 40
        self.bulkSaleBtn:setPositionX(-300)
    end
    if self.tv == nil then
        local function callBack(...)
           return self:eventHandler(...)
        end
        local hd= LuaEventHandler:createHandler(callBack)
        self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth-40,G_VisibleSizeHeight-160-tvY),nil)
        self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
        self.tv:setPosition(ccp(20,tvY))
        self.bgLayer:addChild(self.tv)
        self.tv:setMaxDisToBottomOrTop(300)
    else
        self.tv:setViewSize(CCSizeMake(G_VisibleSizeWidth-40,G_VisibleSizeHeight-160-tvY))
        self.tv:setPosition(ccp(20,tvY))
        self.tv:reloadData()
    end
end

function medalBagDialog:tick()

end

function medalBagDialog:dispose()
    if self.refreshListener then
        eventDispatcher:removeEventListener("medal.data.refresh",self.refreshListener)
        self.refreshListener = nil
    end
    self.showData = nil
    self.singNum = nil
    self.iconSize = nil
    self.cellHeight = nil
    self.bulkSaleBtn = nil
end




