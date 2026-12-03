acJsctDialog=commonDialog:new()

function acJsctDialog:new(callBack)
    local nc={
        layerTab1=nil,
        layerTab2=nil,

        acTab1=nil,
        acTab2=nil,

        initTs = nil,
        callBack = callBack
    }
    setmetatable(nc,self)
    nc.initTs = nil 
    self.__index=self
    G_ap("public/acJsct/acJsct")
    G_ap("public/acJszlg/acJszlgImages")
    G_ap("public/acJsct/acJsctEffect")
    return nc
end

function acJsctDialog:resetTab()
    local index=0
    for k,v in pairs(self.allTabs) do
        local  tabBtnItem=v
        if index==0 then
            tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+20,self.bgSize.height-tabBtnItem:getContentSize().height/2-75)
        else
            tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+24+tabBtnItem:getContentSize().width,self.bgSize.height-tabBtnItem:getContentSize().height/2-75)
        end
        if index==self.selectedTabIndex then
            tabBtnItem:setEnabled(false)
        end
        index=index+1
    end
    self.selectedTabIndex = 0
end

function acJsctDialog:initBg()

    self.vo =  acJsctVoApi:getAcVo()
    local timeTips=GetTTFLabel(getlocal("activity_timeLabel"),G_getLS(20,16))
    timeTips:setColor(ccc3(101,227,254))
    timeTips:setAnchorPoint(ccp(0.5,0.5))
    timeTips:setPosition(ccp(G_SW / 2,G_SH - 165))
    self.bgLayer:addChild(timeTips,4)
    self.timeTips = timeTips

    local timeStr=activityVoApi:getActivityTimeStr(self.vo.st,self.vo.et - 86400)
    local timeLabel=GetTTFLabel(timeStr,G_getLS(20,16))
    timeLabel:setAnchorPoint(ccp(0.5,0.5))
    timeLabel:setPosition(ccp(G_SW / 2, G_SH - 185))
    self.bgLayer:addChild(timeLabel,4)
    self.timeLabel = timeLabel

    local tb = {anchorCcp = ccp(1, 0.5)}
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW - 15, G_SH-175), 4, "ac_jsct_info_des",tb)
end


function acJsctDialog:initTableView()
    if self.panelLineBg then
         self.panelLineBg:setVisible(false)
    end
    self:tabClick(0)
end

function acJsctDialog:tabClick(idx,isEffect)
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
    -- --初始打开和跨天切换时重新获取数据
    if self.initTs == nil or G_isToday(self.initTs) == false then
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.jsct then
                acJsctVoApi:updateData(sData.data.jsct)
                self.initTs = base.serverTime
                callBack()
            end
        end
        socketHelper:jsct_refresh(realSwitchSubTab)
    else
        callBack()
    end
end

function acJsctDialog:hideTabAll()
    for i=1,2 do
        if self then
            if (self["layerTab"..i]~=nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end
function acJsctDialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType==nil then
        tabType=1
    end
    self:switchTab(tabType)
    self:refreshRedPoint()
end

function acJsctDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end
    if self["acTab"..tabType]==nil then
      local tab
      if(tabType==1)then
        require "luascript/script/game/scene/gamedialog/activityAndNote/acJsctTab1"
        tab=acJsctTab1:new()
      else
        require "luascript/script/game/scene/gamedialog/activityAndNote/acJsctTab2"
        tab=acJsctTab2:new()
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

    local vo= acJsctVoApi:getAcVo()
    if tabType == 1 then
        local timeStr=activityVoApi:getActivityTimeStr(vo.st,vo.et - 86400)
        self.timeLabel:setString(timeStr)
        self.timeTips:setString(getlocal("activity_timeLabel"))
    else
        local timeStr=activityVoApi:getActivityTimeStr(vo.et - 86400+60,vo.et)
        self.timeLabel:setString(timeStr)
        self.timeTips:setString(getlocal("recRewardTime"))
    end
end

function acJsctDialog:refreshRedPoint()
    local able = false
    able = acJsctVoApi:isJsctPro()
    if not able then
        for key, value in pairs(self.vo.cr) do
            if key > 1 then
                if value <= 0 then
                    able = true
                end
            end
        end
    end
    self:setNewIconTipVisibleByIdx(able,2)
end

function acJsctDialog:tick()
    local vo=acJsctVoApi:getAcVo()
      if activityVoApi:isStart(vo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
          if self then
              self:close()
              do return end
          end
        else
            if self.acTab1 and self.acTab1.tick then
                self.acTab1:tick()
            end
            if self.acTab2 and self.acTab2.tick then
                self.acTab2:tick()
            end
      end
end

function acJsctDialog:update()
    if self and self.bgLayer then
        for i=1,2 do
            if self["acTab"..i]~=nil and self["acTab"..i].updateUI then
                self["acTab"..i]:updateUI()
            end
        end
    end
end

function acJsctDialog:dispose()
    G_rp("public/acJsct/acJsct")
    G_rp("public/acJszlg/acJszlgImages")
    G_rp("public/acJsct/acJsctEffect")

    if self.callBack then
        self.callBack()
    end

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
