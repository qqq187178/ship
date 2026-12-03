--战略回馈主面板
acZlhkDialog=commonDialog:new()

function acZlhkDialog:new()
    spriteController:addPlist("public/acPdd.plist")
    spriteController:addTexture("public/acPdd.png")
    G_ap("public/heroMinister",1)
    G_ap("public/heroMinisterIcon2",1)
    G_ap("public/heroMinisterIcon3",1)
    G_ap("public/heroMinisterIcon4",1)
    G_ap("public/heroMinisterIcon5",1)
    G_ap("public/heroMinisterIcon6",1)
    G_ap("public/heroministerEff1",1)
    G_ap("public/heroministerEff2",1)
    G_ap("public/heroministerEff3",1)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.layerTab1=nil
    self.layerTab2=nil
    
    self.tab1=nil
    self.tab2=nil
    
    self.refreshTs =  nil
    return nc
end

function acZlhkDialog:resetTab()
    local index=0
    for k,v in pairs(self.allTabs) do
         local  tabBtnItem=v

         if index == 0 then
            tabBtnItem:setPosition(tabBtnItem:getContentSize().width / 2 + 20, self.bgSize.height - tabBtnItem:getContentSize().height / 2 - 80)
        elseif index == 1 then
            tabBtnItem:setPosition(tabBtnItem:getContentSize().width / 2 + 24 + tabBtnItem:getContentSize().width, self.bgSize.height - tabBtnItem:getContentSize().height / 2 - 80)
        end
         if index==self.selectedTabIndex then
             tabBtnItem:setEnabled(false)
         end
         index=index+1
    end
        
    local function callback()
        self.refreshTs = G_getWeeTs(base.serverTime)+86400+10
        self:tabClick(self.selectedTabIndex,false)
    end
    acZlhkVoApi:getAcData(callback)
end


function acZlhkDialog:tabClick(idx,isEffect)
    if self.refreshTs == nil then
        do return end
    end
    if isEffect==false then
    else
        PlayEffect(audioCfg.mouseClick)
    end
    self:tabClickColor(idx)
    self:switchTab(idx+1)
    if self.selectedTabIndex == 1 then
        self.panelLineBg:setVisible(false)
    else
        self.panelLineBg:setVisible(true)
    end
end


function acZlhkDialog:switchTab(tabType)
   	if tabType==nil then
        tabType=1
    end
    if self["tab"..tabType]==nil then
        local tab
        if(tabType==1)then
            require "luascript/script/game/scene/gamedialog/activityAndNote/acZlhkTab1"
            tab=acZlhkTab1:new()
        else
            require "luascript/script/game/scene/gamedialog/activityAndNote/acZlhkTab2"
            tab=acZlhkTab2:new()
        end
        self["tab"..tabType]=tab
        self["layerTab"..tabType]=tab:init(self.layerNum,self)
        self.bgLayer:addChild(self["layerTab"..tabType])
    end
    for i=1,2 do
        if(i==tabType)then
            if(self["layerTab"..i]~=nil)then
                self["layerTab"..i]:setPosition(ccp(0,0))
                self["layerTab"..i]:setVisible(true)
            end
        else
            if(self["layerTab"..i]~=nil)then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end

--updateTab 1 战略优惠 2 战略争霸
function acZlhkDialog:update(updateTab)
    for i=1,2 do
        if (updateTab== nil or updateTab == i) and self["tab"..i]~=nil then
           self["tab"..i]:update()
        end
    end
end

function acZlhkDialog:tick()
    if self.refreshTs then
        local vo=acZlhkVoApi:getAcVo()
        if activityVoApi:isStart(vo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
            if self then
                self:close()
                do return end
            end
        elseif base.serverTime >= self.refreshTs then
            self.refreshTs = G_getWeeTs(base.serverTime)+86400+10
            local function callback( ... )
                self:update()
            end
            acZlhkVoApi:getAcData(callback)
        end
    end
end

function acZlhkDialog:dispose()
    G_rp("public/heroMinister",1)
    G_rp("public/heroMinisterIcon2",1)
    G_rp("public/heroMinisterIcon3",1)
    G_rp("public/heroMinisterIcon4",1)
    G_rp("public/heroMinisterIcon5",1)
    G_rp("public/heroMinisterIcon6",1)
    G_rp("public/heroministerEff1",1)
    G_rp("public/heroministerEff2",1)
    G_rp("public/heroministerEff3",1)
    spriteController:removePlist("public/acPdd.plist")
    spriteController:removeTexture("public/acPdd.png")
    for i=1,2 do
        if self["tab"..i]~=nil then
            self["tab"..i]:dispose()
        end
    end
    self.layerTab1=nil
    self.layerTab2=nil
    
    self.tab1=nil
    self.tab2=nil
    self.refreshTs = nil
end
