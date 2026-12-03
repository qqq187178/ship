seaDrillWarDialog = commonDialog:new()

function seaDrillWarDialog:new()
    local nc={
        layerTab1=nil,
        layerTab2=nil,
        layerTab3=nil,
        layerTab4=nil,

        acTab1=nil,
        acTab2=nil,
        acTab3=nil,
        acTab4=nil,
    }
    setmetatable(nc,self)
    self.__index=self
    self.btnLayerNum = 15

    G_ap("public/seaDrillWar/seaDrillWar")
    G_ap("public/seaDrillWar/seaDrillWarEffect")
    G_ap("public/acBbw/acBbwImages2021")
    G_ap("public/acCND21/acCND21")

    require("luascript/script/game/scene/gamedialog/seaDrillWar/seaDrillWarTab1")
    require("luascript/script/game/scene/gamedialog/seaDrillWar/seaDrillWarTab2")
    require("luascript/script/game/scene/gamedialog/seaDrillWar/seaDrillWarTab3")
    require("luascript/script/game/scene/gamedialog/seaDrillWar/seaDrillWarTab4")

    return nc
end

function seaDrillWarDialog:resetTab()
    local index=0
    for k,v in pairs(self.allTabs) do
         local  tabBtnItem=v
         self.btnY=G_VisibleSizeHeight-tabBtnItem:getContentSize().height/2-80
         if index==0 then
            tabBtnItem:setPosition(100,self.btnY)
         elseif index==1 then
            tabBtnItem:setPosition(248,self.btnY)
         elseif index==2 then
            tabBtnItem:setPosition(394,self.btnY)
         elseif index==3 then
            tabBtnItem:setPosition(540,self.btnY)
         end
         if index==self.selectedTabIndex then
             tabBtnItem:setEnabled(false)
         end
         index=index+1
    end
end

function seaDrillWarDialog:initTableView( ... )
    self.specialTabBtn:setTouchPriority(-(self.layerNum-1)*20-18)
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end    
    self.redPoint = G_addSp(self.bgLayer,ccp(310,G_SH-90),"newNumBg.png",{anchorCcp=ccp(0.5,0.5),childNum=18})
    self.redPoint:setVisible(seaDrillWarVoApi:taskCanReward())

    local function refreshEventListener1(event,data)
        if self:checkCanRefresh() == false then
            do return end
        end
        self.redPoint:setVisible(seaDrillWarVoApi:taskCanReward())
    end
    self.eventListener1 = refreshEventListener1
    eventDispatcher:addEventListener("seaDrillWar.task",refreshEventListener1)
    self:tabClick(0)
end

function seaDrillWarDialog:tabClick(idx,isEffect)
    if isEffect==false then
    else
        PlayEffect(audioCfg.mouseClick)
    end
    local function callBack()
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
    callBack()
end

function seaDrillWarDialog:hideTabAll()
    for i=1,4 do
        if self then
            if (self["layerTab"..i]~=nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end
function seaDrillWarDialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType==nil then
        tabType=1
    end
    self:switchTab(tabType)
end

function seaDrillWarDialog:switchTab(tabType)
    
    if tabType==nil then
        tabType=1
    end

    seaDrillWarVoApi:setData("curTab",tabType)

    if self["acTab"..tabType]==nil then
      local tab
      if(tabType==1)then
        tab=seaDrillWarTab1:new()
      elseif(tabType==2)then
        tab=seaDrillWarTab2:new()
      elseif(tabType==3)then
        tab=seaDrillWarTab3:new()
      else
        tab=seaDrillWarTab4:new()
      end
      self["acTab"..tabType]=tab
      self["layerTab"..tabType]=tab:init(self.layerNum,self)
      self.bgLayer:addChild(self["layerTab"..tabType],10)
    end
    for i=1,4 do
      if(i==tabType)then
        if(self["layerTab"..i]~=nil)then
          self["layerTab"..i]:setPosition(ccp(0,0))
          self["layerTab"..i]:setVisible(true)
                if self["acTab"..tabType].updateUI then
                    self["acTab"..tabType]:updateUI()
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

function seaDrillWarDialog:dispose()
    G_rp("public/seaDrillWar/seaDrillWar")
    G_rp("public/seaDrillWar/seaDrillWarEffect")
    G_rp("public/acBbw/acBbwImages2021")
    G_rp("public/acCND21/acCND21")
    for i=1,4 do
		if (self["acTab"..i]~=nil and self["acTab"..i].dispose) then
			self["acTab"..i]:dispose()
		end
	end
    eventDispatcher:removeEventListener("seaDrillWar.task",self.eventListener1)
    base:removeFromNeedRefresh(self.acTab1)
    base:removeFromNeedRefresh(self.acTab2)
    base:removeFromNeedRefresh(self.acTab4)
end