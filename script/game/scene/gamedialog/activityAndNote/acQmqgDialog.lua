acQmqgDialog = commonDialog:new()

function acQmqgDialog:new(callBack)
    local nc={
        layerTab1=nil,
        layerTab2=nil,

        acTab1=nil,
        acTab2=nil,

        callback=callBack,
    }
    setmetatable(nc,self)
    self.__index=self

    G_ap("public/acQmqg/acQmqg")
    G_ap("public/acQmqg/acQmqg2")
   
    return nc
end

function acQmqgDialog:resetTab()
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

function acQmqgDialog:initTableView()
    local function callback(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true and sData.data.qmqg then
            acQmqgVoApi:updateData(sData.data.qmqg)
            self:initTitle()
            self:tabClick(0)
            self.specialTabBtn:setTouchPriority(-(self.layerNum-1)*20-5)
        end
    end
    socketHelper:qmqg_refresh(callback)
end

function acQmqgDialog:initTitle()
    self.panelLineBg:setVisible(false)
    local vo = acQmqgVoApi:getAcVo()

    local banner = "public/acQmqg/ac_qmqg_banner.jpg"
    if vo.acCfg.version == 2 then
        banner = "public/acQmqg/ac_qmqg_banner_v2.jpg"
    elseif vo.acCfg.version == 3 then
            banner = "public/acQmqg/ac_qmqg_banner_v3.jpg"
    end
    
    local bkg = CCSprite:create(banner)
    bkg:setAnchorPoint(ccp(0.5,1))
    bkg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-80))
    self.bgLayer:addChild(bkg)

    local forbid = G_addScale9Sp(self.bgLayer,ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-80),"BlackAlphaBg.png",CCRect(0,0,0,0),CCSizeMake(640,318),{anchorCcp=ccp(0.5,1)})
    forbid:setOpacity(1)
    forbid:setTouchPriority(-(self.layerNum-1)*20-4)

    self.redPoint1 = G_addSp(self.bgLayer,ccp(G_SW/2-50,G_SH-100),"newNumBg.png",{anchorCcp=ccp(0.5,0.5)})
    self.redPoint1:setVisible(acQmqgVoApi:canReward1())
    self.redPoint2 = G_addSp(self.bgLayer,ccp(G_SW-50,G_SH-100),"newNumBg.png",{anchorCcp=ccp(0.5,0.5)})
    self.redPoint2:setVisible(acQmqgVoApi:canReward2())
end

function acQmqgDialog:tabClick(idx,isEffect)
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

function acQmqgDialog:hideTabAll()
    for i=1,2 do
        if self then
            if (self["layerTab"..i]~=nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end

function acQmqgDialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType==nil then
        tabType=1
    end
    self:switchTab(tabType)
end
function acQmqgDialog:switchTab(tabType)
    require("luascript/script/game/scene/gamedialog/activityAndNote/acQmqgTab1")
    require("luascript/script/game/scene/gamedialog/activityAndNote/acQmqgTab2")
    if tabType==nil then
        tabType=1
    end
    if self["acTab"..tabType]==nil then
      local tab
      if(tabType==1)then
        tab=acQmqgTab1:new()
      elseif(tabType==2)then
        tab=acQmqgTab2:new()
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

function acQmqgDialog:updateRp()
    self.redPoint1:setVisible(acQmqgVoApi:canReward1())
    self.redPoint2:setVisible(acQmqgVoApi:canReward2())
end


function acQmqgDialog:dispose()
    G_rp("public/acQmqg/acQmqg")
    G_rp("public/acQmqg/acQmqg2")

    G_rj("public/acQmqg/ac_qmqg_banner.jpg")
end