acYjqxDialog=commonDialog:new()

function acYjqxDialog:new()
    local nc={
        layerTab1=nil,
        layerTab2=nil,

        acTab1=nil,
        acTab2=nil,

        initTs = nil,
    }
    setmetatable(nc,self)
    nc.initTs = nil 
    self.__index=self
    G_ap("public/acJszlg/acJszlgEff")       --任务宝箱特效
    G_ap("public/acJszlg/acJszlgImages")
    G_ap("public/acYjqx/acYjqx")
    G_ap("public/acYjqx/acYjqx2")
    G_ap("public/acYjqx/acYjqxEff")
    G_ap("public/supplyShop/supplyShopImages")
    return nc
end

function acYjqxDialog:resetTab()
    local index=0
    local index=0
    local tabHeight=0
    for k,v in pairs(self.allTabs) do
         local  tabBtnItem=v

         if index==0 then
         tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+20,self.bgSize.height-tabBtnItem:getContentSize().height/2-80-tabHeight)
         elseif index==1 then
         tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+23+tabBtnItem:getContentSize().width,self.bgSize.height-tabBtnItem:getContentSize().height/2-80-tabHeight)
         elseif index==2 then
         tabBtnItem:setPosition(521,self.bgSize.height-tabBtnItem:getContentSize().height/2-80-tabHeight)

         end
         if index==self.selectedTabIndex then
             tabBtnItem:setEnabled(false)
         end
         index=index+1
    end
    self.selectedTabIndex = 0
end

function acYjqxDialog:initBg()
    self.vo =  acYjqxVoApi:getAcVo()
    local str = "public/acYjqx/ac_yjqx_bg_v" .. self.vo.appear .. ".jpg"
    local xxBkg =CCSprite:create(str)
    xxBkg:setAnchorPoint(ccp(0,1))
    xxBkg:setPosition(0,G_SH- 79)
    self.bgLayer:addChild(xxBkg)
    self.bkg = xxBkg

    local bannerPic = "ac_yjqx_banner.png"
    if self.vo and self.vo.appear and self.vo.appear >= 6 then
        bannerPic = "ac_yjqx_banner_v"..self.vo.appear..".png"
    elseif self.vo and self.vo.appear and self.vo.appear >= 3 then
        bannerPic = "ac_yjqx_banner_v3.png"
    end
    self.banner = G_addSp(self.bgLayer, ccp(0,G_SH - 75 - 256), bannerPic, {childNum = 0,anchorCcp=ccp(0,0)})

    local timeTips=GetTTFLabel(getlocal("activity_timeLabel") .. " :",G_getLS(20,16))
    timeTips:setColor(ccc3(101,227,254))
    timeTips:setAnchorPoint(ccp(0.5,0.5))
    timeTips:setPosition(ccp(G_SW / 2,G_SH - 165))
    self.bgLayer:addChild(timeTips,4)
    self.timeTips = timeTips

    local timeStr=activityVoApi:getActivityTimeStr(self.vo.st,self.vo.et)
    local timeLabel=GetTTFLabel(timeStr,G_getLS(20,16))
    timeLabel:setAnchorPoint(ccp(0.5,0.5))
    timeLabel:setPosition(ccp(G_SW / 2, G_SH - 185))
    self.bgLayer:addChild(timeLabel,99)
    self.timeLabel = timeLabel

    local tb = {anchorCcp = ccp(1, 0.5)}
    local headStr = "ac_yjqx_info_des"
    if self.vo and self.vo.appear and self.vo.appear >= 3 then
        headStr = "ac_yjqx_info_v"..self.vo.appear.."_des"
    end
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW - 15, G_SH-175), 5, headStr,tb)
end


function acYjqxDialog:initTableView()
    if self.panelLineBg then
         self.panelLineBg:setVisible(false)
    end
    self:tabClick(0)
end

function acYjqxDialog:tabClick(idx,isEffect)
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
            if ret==true and sData.data.yjqx then
                acYjqxVoApi:updateData(sData.data.yjqx)
                self.initTs = base.serverTime
                callBack()
            end
        end
        socketHelper:yjqx_refresh(realSwitchSubTab)
    else
        callBack()
    end
end

function acYjqxDialog:hideTabAll()
    for i=1,3 do
        if self then
            if (self["layerTab"..i]~=nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end
function acYjqxDialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType==nil then
        tabType=1
    end
    self:switchTab(tabType)
    self:refreshRedPoint()
end

function acYjqxDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end
    if self["acTab"..tabType]==nil then
      local tab
      if(tabType==1)then
        require "luascript/script/game/scene/gamedialog/activityAndNote/acYjqxTab1"
        tab=acYjqxTab1:new()
      elseif tabType==2 then 
        require "luascript/script/game/scene/gamedialog/activityAndNote/acYjqxTab2"
        tab=acYjqxTab2:new()
      elseif tabType==3 then 
        require "luascript/script/game/scene/gamedialog/activityAndNote/acYjqxTab3"
        tab=acYjqxTab3:new()
    end
      self["acTab"..tabType]=tab
      self["layerTab"..tabType]=tab:init(self.layerNum,self)
      self.bgLayer:addChild(self["layerTab"..tabType])
    end
    for i=1,3 do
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

    self.bkg:setVisible(tabType == 1)
    self.banner:setVisible(tabType ~= 1)
end

function acYjqxDialog:refreshRedPoint()
    for key, value in pairs(self.allTabs) do
        local able = false
        if key == 1 then
            able = acYjqxVoApi:checkR1Point()
        elseif key == 2 then
            able = acYjqxVoApi:checkTaskPoint() or acYjqxVoApi:checkR2Point()
        elseif key == 3 then

        end
        self:setNewIconTipVisibleByIdx(able,key)
    end
end

-- function acYjqxDialog:tick()
--     local vo=acYjqxVoApi:getAcVo()
--       if activityVoApi:isStart(vo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
--           if self then
--               self:close()
--               do return end
--           end
--         else
--             if self.acTab1 and self.acTab1.tick then
--                 self.acTab1:tick()
--             end
--             if self.acTab2 and self.acTab2.tick then
--                 self.acTab2:tick()
--             end
--       end
-- end

function acYjqxDialog:update()
    if self and self.bgLayer then
        for i=1,3 do
            if self["acTab"..i]~=nil and self["acTab"..i].updateUI then
                self["acTab"..i]:updateUI()
            end
        end
    end
end

function acYjqxDialog:dispose()
    G_rp("public/acJszlg/acJszlgImages")
    G_rp("public/acYjqx/acYjqx")
    G_rp("public/acYjqx/acYjqx2")
    G_rp("public/acJszlg/acJszlgEff")       --任务宝箱特效
    G_rp("public/acYjqx/acYjqxEff")
    G_rp("public/supplyShop/supplyShopImages")
    if self.vo and self.vo.appear then
        local str = "public/acYjqx/ac_yjqx_bg_v" .. self.vo.appear .. ".jpg"
        G_rj(str)
    end
    
    if self.acTab1 then
        self.acTab1:dispose()
    end
    if self.acTab2 then
        self.acTab2:dispose()
    end

    if self.acTab3 then
        self.acTab3:dispose()
    end

    self.layerTab1=nil
    self.layerTab2=nil
    self.layerTab3=nil
    
    self.acTab1=nil
    self.acTab2=nil
    self.acTab3=nil

    self.initTs = nil
end
