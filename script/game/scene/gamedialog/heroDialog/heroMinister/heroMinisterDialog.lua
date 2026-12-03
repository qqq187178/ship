heroMinisterDialog=commonDialog:new()

function heroMinisterDialog:new()
    local nc={
        layerTab1=nil,
        layerTab2=nil,
        layerTab3=nil,
        layerTab4=nil,

        heroMinisterTab1=nil,
        heroMinisterTab2=nil,
        heroMinisterTab3=nil,
        heroMinisterTab4=nil,
    }
    setmetatable(nc,self)
    self.__index=self


  require "luascript/script/game/scene/gamedialog/heroDialog/heroMinister/heroMinisterTab1"
  require "luascript/script/game/scene/gamedialog/heroDialog/heroMinister/heroMinisterTab2"
  require "luascript/script/game/scene/gamedialog/heroDialog/heroMinister/heroMinisterTab3"
  require "luascript/script/game/scene/gamedialog/heroDialog/heroMinister/heroMinisterTab4"

    G_ap("public/heroMinister",1)
    G_ap("public/heroMinisterIcon2",1)
    G_ap("public/heroMinisterIcon3",1)
    G_ap("public/heroMinisterIcon4",1)
    G_ap("public/heroMinisterIcon5",1)
    G_ap("public/heroMinisterIcon6",1)
    G_ap("public/heroministerEff1",1)
    G_ap("public/heroministerEff2",1)
    G_ap("public/heroministerEff3",1)
   
   self.titleSize=G_getLS(22,18)
    return nc
end

function heroMinisterDialog:getTabBtnPic(tabNum)
    return "minister_tabBtn2.png","minister_tabBtn1.png"
end

function heroMinisterDialog:resetTab()
    local btnW=160
    local btnH=50
    local btnY=self.bgSize.height-btnH*0.5-80

    for k,v in pairs(self.allTabs) do
        local btnX=90+(k-1)*btnW+btnW*0.5
        v:setPosition(btnX, btnY)

        if self.selectedTabIndex==k then
            v:setEnabled(false)
        end

        if k==4 then
            v:setPosition(9999,99999)
        end
    end
end

function heroMinisterDialog:resetForbidLayer()
    if self and self.selectedTabIndex and self.topforbidSp and self.bottomforbidSp then
        self.topforbidSp:setContentSize(CCSizeMake(0, 0))
        self.bottomforbidSp:setContentSize(CCSizeMake(0, 0))
    end
end

function heroMinisterDialog:initTableView()
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
    
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    local function callBack(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-10,self.bgLayer:getContentSize().height-85-120),nil)
    self.tv:setPosition(ccp(30,165))

    self:tabClick(0)
end

function heroMinisterDialog:tabClick(idx,isEffect)
    for k,v in pairs(self.allTabs) do
        if v:getTag()==idx then
            v:setEnabled(false)
            self:getDataByIdx(idx+1)
            self.selectedTabIndex=idx
        else
            v:setEnabled(true)
        end
    end
end

function heroMinisterDialog:hideTabAll()
    for i=1,4 do
        if self then
            if (self["layerTab"..i]~=nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end
function heroMinisterDialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType==nil then
        tabType=1
    end
    self:switchTab(tabType)
end

function heroMinisterDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end
    if self["heroMinisterTab"..tabType]==nil then
        local tab
        if tabType==1 then
            tab=heroMinisterTab1:new()
        elseif tabType==2 then
            tab=heroMinisterTab2:new()
        elseif tabType==3 then
            tab=heroMinisterTab3:new()
        elseif tabType==4 then
            tab=heroMinisterTab4:new()
        end
        self["heroMinisterTab"..tabType]=tab
        self["layerTab"..tabType]=tab:init(self.layerNum,self)
        self.bgLayer:addChild(self["layerTab"..tabType],10)
    end
    for i=1,4 do
        if(i==tabType)then
            if(self["layerTab"..i]~=nil)then
                self["layerTab"..i]:setPosition(ccp(0,0))
                self["layerTab"..i]:setVisible(true)
                if self["heroMinisterTab"..tabType].updateUI then
                    self["heroMinisterTab"..tabType]:updateUI()
                end
            end
        else
            if(self["layerTab"..i]~=nil)then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end

function heroMinisterDialog:tick()
    if self and self.bgLayer then
        for i=1,4 do
            if self["heroMinisterTab"..i]~=nil and self["heroMinisterTab"..i].tick then
                self["heroMinisterTab"..i]:tick()
            end
        end
    end
end

function heroMinisterDialog:update()
    if self.heroMinisterTab1 then
        self.heroMinisterTab1:updateUI()
    end
    if self.heroMinisterTab2 then
        self.heroMinisterTab2:updateUI()
    end
    if self.heroMinisterTab3 then
        self.heroMinisterTab3:updateUI()
    end
    if self.heroMinisterTab4 then
        self.heroMinisterTab4:updateUI()
    end
end

function heroMinisterDialog:refreshIconTipVisible()
end

function heroMinisterDialog:dispose()
    G_rp("public/heroMinister")
    G_rp("public/heroMinisterIcon2")
    G_rp("public/heroMinisterIcon3")
    G_rp("public/heroMinisterIcon4")
    G_rp("public/heroMinisterIcon5")
    G_rp("public/heroMinisterIcon6")
    G_rp("public/heroministerEff1")
    G_rp("public/heroministerEff2")
    G_rp("public/heroministerEff3")
    
    if self.heroMinisterTab1 then
        self.heroMinisterTab1:dispose()
    end
    if self.heroMinisterTab2 then
        self.heroMinisterTab2:dispose()
    end
    if self.heroMinisterTab3 then
        self.heroMinisterTab3:dispose()
    end
    if self.heroMinisterTab4 then
        self.heroMinisterTab4:dispose()
    end

    self.layerTab1=nil
    self.layerTab2=nil
    self.layerTab3=nil
    self.layerTab4=nil
    
    self.heroMinisterTab1=nil
    self.heroMinisterTab2=nil
    self.heroMinisterTab3=nil
    self.heroMinisterTab4=nil
end
