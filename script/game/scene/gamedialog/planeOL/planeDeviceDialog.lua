planeDeviceDialog=commonDialog:new()

function planeDeviceDialog:new(tab,isFromControl,posIndex,placeIndex)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    
    nc.tab1=nil
    nc.tab2=nil

    nc.layerTab1=nil
    nc.layerTab2=nil

    nc.selectedTabIndex = tab or 0
    nc.isFromControl = isFromControl
    nc.posIndex = posIndex or 1
    nc.placeIndex = placeIndex or nil

    return nc
end

function planeDeviceDialog:initTableView()
    self.panelLineBg:setVisible(false)
    
    local function refresh(event,data)
        if data and data.type then
            self:update(data.type)
        end
    end
    self.refreshListener=refresh
    eventDispatcher:addEventListener("plane.ol.refresh",refresh)
end

function planeDeviceDialog:resetTab()
    local index=0
    for k,v in pairs(self.allTabs) do
        local  tabBtnItem=v
        if index==0 then
            tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+20,self.bgSize.height-tabBtnItem:getContentSize().height/2-87)
        else
            tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+24+tabBtnItem:getContentSize().width,self.bgSize.height-tabBtnItem:getContentSize().height/2-87)
        end
        if index==self.selectedTabIndex then
            tabBtnItem:setEnabled(false)
        end
        index=index+1
    end
    self:tabClick(self.selectedTabIndex,false)
end

function planeDeviceDialog:tabClick(idx,isEffect)
    if isEffect==false then
    else
        PlayEffect(audioCfg.mouseClick)
    end
    self:switchTab(self.selectedTabIndex+1)
end


function planeDeviceDialog:switchTab(tType)
    if tType==1 then
        if self.layerTab1 == nil then
            require "luascript/script/game/scene/gamedialog/planeOL/planeDeviceDialogTab1"
            self.tab1 = planeDeviceDialogTab1:new()
            self.layerTab1 = self.tab1:init(self.layerNum, self, self.posIndex, self.placeIndex)
            self.bgLayer:addChild(self.layerTab1)
            if self.posIndex then
                self.posIndex = nil
            end
            if self.placeIndex then
                self.placeIndex = nil
            end
        end
    elseif tType==2 then
        if self.layerTab2 == nil then
            require "luascript/script/game/scene/gamedialog/planeOL/planeDeviceDialogTab2"
            self.tab2 = planeDeviceDialogTab2:new()
            self.layerTab2 = self.tab2:init(self.layerNum, self)
            self.bgLayer:addChild(self.layerTab2)
        end
    end

    for k=1,2 do
        if k==tType then
            if self["layerTab"..k] then
                self["layerTab"..k]:setPosition(ccp(0,0))
                self["layerTab"..k]:setVisible(true)
            end
        else
            if self["layerTab"..k] then
                self["layerTab"..k]:setPosition(ccp(999999,0))
                self["layerTab"..k]:setVisible(false)
            end
        end
    end
end
--updateType 参考接口上所对应数字
function planeDeviceDialog:update(updateType)
    if self.tab1 then
        self.tab1:update(updateType)
    end
    if self.tab2 then
        self.tab2:update(updateType)
    end
end


function planeDeviceDialog:dispose()
    if self.isFromControl ~= true then
        eventDispatcher:dispatchEvent("plane.guid.update")
        self.isFromControl = nil
    end
    if self.refreshListener then
        eventDispatcher:removeEventListener("plane.ol.refresh",self.refreshListener)
        self.refreshListener = nil
    end

    self.posIndex = nil
    self.placeIndex = nil

    if self.tab1 then
        self.tab1:dispose()
        self.tab1=nil
    end
    if self.tab2 then
        self.tab2:dispose()
        self.tab2=nil
    end

    self.layerTab1=nil
    self.layerTab2=nil
end
