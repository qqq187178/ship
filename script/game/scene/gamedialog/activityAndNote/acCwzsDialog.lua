acCwzsDialog=commonDialog:new()

function acCwzsDialog:new()
    local nc={
        layerTab1=nil,
        layerTab2=nil,

        acTab1=nil,
        acTab2=nil,

        initTs = nil,
    }
    setmetatable(nc,self)
    self.__index=self
    G_ap("public/acCwzs/acCwzs")
    G_ap("public/acCwzs/acCwzsEffect1")
    return nc
end

function acCwzsDialog:resetTab()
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

function acCwzsDialog:initTableView()
    if self.panelLineBg then
         self.panelLineBg:setVisible(false)
      end
    
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    
    self.vo =  acCwzsVoApi:getAcVo()

    local timeTips=GetTTFLabel(getlocal("activity_timeLabel") .. " :",G_getLS(20,16))
    timeTips:setColor(ccc3(101,227,254))
    timeTips:setAnchorPoint(ccp(0.5,0.5))
    timeTips:setPosition(ccp(G_SW / 2,G_SH - 167))
    self.bgLayer:addChild(timeTips,4)
    self.timeTips = timeTips

    local timeStr=activityVoApi:getActivityTimeStr(self.vo.st,self.vo.et)
    local timeLabel=GetTTFLabel(timeStr,G_getLS(20,16))
    timeLabel:setAnchorPoint(ccp(0.5,0.5))
    timeLabel:setPosition(ccp(G_SW / 2,G_getPy(timeTips) - 23))
    self.bgLayer:addChild(timeLabel,4)
    self.timeLabel = timeLabel
    local tb = {paramTb = {},childNum = 4,anchorCcp = ccp(1, 0.5)}
    local a,btnInfo = G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW - 12, G_SH-184), 5, "ac_cwzs_info_v".. self.vo.appear .. "_des",tb)
    self.btnInfo = btnInfo
    self:tabClick(0)
end

function acCwzsDialog:tabClick(idx,isEffect)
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
    -- if self.initTs == nil or G_isToday(self.initTs) == false then
    --     local function realSwitchSubTab(fn,data)
    --         local ret,sData=base:checkServerData(data)
    --         if ret==true and sData.data.wnxp then
    --             acWnxpVoApi:updateData(sData.data.wnxp)
    --             self.initTs = base.serverTime
    --             callBack()
    --         end
    --     end
    --     socketHelper:wnxp_refresh(realSwitchSubTab)
    -- else
        callBack()
    -- end
end

function acCwzsDialog:refreshRedPoint()
    for key, value in pairs(self.allTabs) do
        local able = false
        if key == 2 then
            able = acCwzsVoApi:canReward()
        end
        self:setNewIconTipVisibleByIdx(able,key)
    end
end

function acCwzsDialog:hideTabAll()
    for i=1,2 do
        if self then
            if (self["layerTab"..i]~=nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end
function acCwzsDialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType==nil then
        tabType=1
    end
    self:switchTab(tabType)
    self:refreshRedPoint()
end

function acCwzsDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end
    if self["acTab"..tabType]==nil then
      local tab
      if(tabType==1)then
        require "luascript/script/game/scene/gamedialog/activityAndNote/acCwzsTab1"
        tab=acCwzsTab1:new()
      else
        require "luascript/script/game/scene/gamedialog/activityAndNote/acCwzsTab2"
        tab=acCwzsTab2:new()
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
    if tabType == 1 then
        self.timeTips:setPositionY(G_SH - 167)
        self.timeLabel:setPositionY(G_getPy(self.timeTips) - 23)
        self.btnInfo:setPositionY(G_SH - 184)
    else
        self.timeTips:setPositionY(G_SH - 220)
        self.timeLabel:setPositionY(G_getPy(self.timeTips) - 23)
        self.btnInfo:setPositionY(G_SH - 242)
    end
end

function acCwzsDialog:tick()
    if acCwzsVoApi:acIsStop()==true then
        self:close()
    end
end

function acCwzsDialog:update()
    if self and self.bgLayer then
        for i=1,2 do
            if self["acTab"..i]~=nil and self["acTab"..i].updateUI then
                self["acTab"..i]:updateUI()
            end
        end
    end
end

function acCwzsDialog:dispose()
    G_rp("public/acCwzs/acCwzs")
    G_rp("public/acCwzs/acCwzsEffect1")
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
