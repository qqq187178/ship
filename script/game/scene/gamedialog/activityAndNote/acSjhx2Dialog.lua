--收集海星主面板(202-4服)
acSjhx2Dialog=commonDialog:new()

function acSjhx2Dialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    G_ap("public/acSjhx/acSjhxImage1")
    G_ap("public/acSjhx/acSjhx2")
    G_ap("public/acSjhx/acSjhx2Eff")
    self.btnLayerNum = 15
    return nc
end

function acSjhx2Dialog:resetTab()
    local index=0
    for k,v in pairs(self.allTabs) do
         local  tabBtnItem=v
         local sc=1.05
         tabBtnItem:setScale(sc)
         if index==0 then
          tabBtnItem:setPosition(tabBtnItem:getContentSize().width*0.5*sc+5,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
         elseif index==1 then
          tabBtnItem:setPosition(tabBtnItem:getContentSize().width*1.5*sc+10,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
         end

         if index==self.selectedTabIndex then
             tabBtnItem:setEnabled(false)
         end
         index=index+1
    end
    self.selectedTabIndex = 0
end

function acSjhx2Dialog:initTableView()
    self.panelLineBg:setOpacity(0)
    -- local cb = function(fn,data)
    --     local ret, sData = base:checkServerData(data)
    --     if ret == true and sData.data.sjhx2 then
    --         acShjx2VoApi:updateData(sData.data.sjhx2)
    self:initTitle()
    --     end
    -- end
    -- socketHelper:sjhx2_refresh(cb)
end

function acSjhx2Dialog:initTitle()
    self:tabClick(0)
end

function acSjhx2Dialog:tabClick(idx,isEffect)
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

function acSjhx2Dialog:hideTabAll()
    for i=1,2 do
        if self then
            if (self["layerTab"..i]~=nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end

function acSjhx2Dialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType==nil then
        tabType=1
    end
    self:switchTab(tabType)
end

function acSjhx2Dialog:switchTab(tabType)
    require("luascript/script/game/scene/gamedialog/activityAndNote/acSjhx2Tab1")
    require("luascript/script/game/scene/gamedialog/activityAndNote/acSjhx2Tab2")
    if tabType==nil then
        tabType=1
    end
    if self["acTab"..tabType]==nil then
      local tab
      if(tabType==1)then
        tab=acSjhx2Tab1:new()
      elseif(tabType==2)then
        tab=acSjhx2Tab2:new()
      end
      self["acTab"..tabType]=tab
      self["layerTab"..tabType]=tab:init(self.layerNum,self)
      self.bgLayer:addChild(self["layerTab"..tabType],10)
    end
    for i=1,2 do
      if(i==tabType)then
        if(self["layerTab"..i]~=nil)then
          self["layerTab"..i]:setPosition(ccp(0,0))
          self["layerTab"..i]:setVisible(true)
                if self["acTab"..tabType].updateUI then
                    --self["acTab"..tabType]:updateUI()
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

function acSjhx2Dialog:tick()
    if self.acTab1 and self.acTab1.tick then
        self.acTab1:tick()
    end
    if self.acTab2 and self.acTab2.tick then
        self.acTab2:tick()
    end
end

function acSjhx2Dialog:dispose()
    G_rp("public/acSjhx/acSjhxImage1")
    G_rp("public/acSjhx/acSjhx2")
    G_rp("public/acSjhx/acSjhx2Eff")
end
