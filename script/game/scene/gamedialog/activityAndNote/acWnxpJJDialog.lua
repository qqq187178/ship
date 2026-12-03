acWnxpJJDialog=commonDialog:new()

function acWnxpJJDialog:new()
    local nc={
        layerTab1=nil,
        layerTab2=nil,

        acTab1=nil,
        acTab2=nil,

        initTs = nil,
    }
    setmetatable(nc,self)
    self.__index=self
    G_ap("public/acWnxpJJ/acWnxpJJ")
    return nc
end

function acWnxpJJDialog:resetTab()
    local index=0
    for k,v in pairs(self.allTabs) do
        local  tabBtnItem=v
        if index==0 then
            tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+20,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
        else
            tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+24+tabBtnItem:getContentSize().width,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
        end
        if index==self.selectedTabIndex then
            tabBtnItem:setEnabled(false)
        end
        index=index+1
    end
    self.selectedTabIndex = 0
end

function acWnxpJJDialog:initTableView()
    if self.panelLineBg then
         self.panelLineBg:setVisible(false)
      end
    
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)

    self:tabClick(0)
end

function acWnxpJJDialog:tabClick(idx,isEffect)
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
    --初始打开和跨天切换时重新获取数据
    if self.initTs == nil or G_isToday(self.initTs) == false then
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.wnxp then
                acWnxpVoApi:updateData(sData.data.wnxp)
                self.initTs = base.serverTime
                callBack()
            end
        end
        socketHelper:wnxp_refresh(realSwitchSubTab)
    else
        callBack()
    end
end

function acWnxpJJDialog:hideTabAll()
    for i=1,2 do
        if self then
            if (self["layerTab"..i]~=nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end
function acWnxpJJDialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType==nil then
        tabType=1
    end
    self:switchTab(tabType)
end

function acWnxpJJDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end
    if self["acTab"..tabType]==nil then
      local tab
      if(tabType==1)then
        require "luascript/script/game/scene/gamedialog/activityAndNote/acWnxpJJTab1"
        tab=acWnxpJJTab1:new()
      else
        require "luascript/script/game/scene/gamedialog/activityAndNote/acWnxpJJTab2"
        tab=acWnxpJJTab2:new()
      end
      self["acTab"..tabType]=tab
      self["layerTab"..tabType]=tab:init(self.layerNum,self)
      self.bgLayer:addChild(self["layerTab"..tabType])
    end
    for i=1,2 do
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

function acWnxpJJDialog:tick()
    if acWnxpVoApi:acIsStop()==true then
        self:close()
    end
end

function acWnxpJJDialog:update()
    if self and self.bgLayer then
        for i=1,2 do
            if self["acTab"..i]~=nil and self["acTab"..i].updateUI then
                self["acTab"..i]:updateUI()
            end
        end
    end
end

function acWnxpJJDialog:dispose()
    G_rp("public/acWnxpJJ/acWnxpJJ")
    
    if self.acTab1 then
        self.acTab1:dispose()
    end
    if self.acTab2 then
        self.acTab2:dispose()
    end

    self.layerTab1=nil
    self.layerTab2=nil
    
    self.acTab1=nil
    self.acTab2=nil

    self.initTs = nil
end
