acLphmDialog=commonDialog:new()

function acLphmDialog:new()
  local nc={}
  setmetatable(nc,self)
  self.__index=self
  self.acTab1=nil
  self.acTab2=nil
  self.layerTab1=nil
  self.layerTab2=nil

  require "luascript/script/config/gameconfig/lphmCfg"
  local vo=acLphmVoApi:getAcVo()
  local cfg=lphmCfg["cfg"..vo.version]
  vo:updateSpecialData(cfg)
  return nc
end

-- function acLphmDialog:doUserHandler()
--     self:showActivityBg(175)
-- end

function acLphmDialog:resetForbidLayer()
    if self and self.selectedTabIndex and self.topforbidSp and self.bottomforbidSp then
        if (self.selectedTabIndex == 1) then
            self.topforbidSp:setPosition(ccp(0, self.bgLayer:getContentSize().height - 175 + 70))
            self.topforbidSp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width, 175 + 70))
            self.bottomforbidSp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width, 165))
        elseif (self.selectedTabIndex == 0) then
            self.topforbidSp:setContentSize(CCSizeMake(0, 0))
            self.bottomforbidSp:setContentSize(CCSizeMake(0, 0))
        end
    end
end

function acLphmDialog:resetTab()
  local index=0
    for k,v in pairs(self.allTabs) do
         local  tabBtnItem=v
         tabBtnItem:setScale(1.05)
         if index==0 then
          tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+10,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
         elseif index==1 then
          tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+30+tabBtnItem:getContentSize().width,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
         end

         if index==self.selectedTabIndex then
             tabBtnItem:setEnabled(false)
         end
         index=index+1
    end
    self.selectedTabIndex = 0
end

function acLphmDialog:initTableView()
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
    self:tabClick(0,false)
end
function acLphmDialog:tabClick(idx,isEffect)
    if(isEffect)then
      PlayEffect(audioCfg.mouseClick)
    end

    local function realSwitchSubTab(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.lphm then
          acLphmVoApi:updata(sData.data.lphm) 
          if self.bgLayer==nil then
            do return end
          end
          for k,v in pairs(self.allTabs) do
            if v:getTag()==idx then
              v:setEnabled(false)
              self.selectedTabIndex=idx
            else
              v:setEnabled(true)
            end
          end
          if(idx==0)then
            if(self.acTab1==nil)then
              self.acTab1=acLphmTab1:new()
              self.layerTab1=self.acTab1:init(self.layerNum)
              self.bgLayer:addChild(self.layerTab1)
            end
            if self.layerTab1 then
              self.layerTab1:setPosition(ccp(0,0))
              self.layerTab1:setVisible(true)
              self.acTab1:updateUI()
            end
            if self.layerTab2 then
              self.layerTab2:setPosition(ccp(999333,0))
              self.layerTab2:setVisible(false)
            end
          elseif(idx==1)then
            if(self.acTab2==nil)then
              self.acTab2=acLphmTab2:new()
              self.layerTab2=self.acTab2:init(self.layerNum)
              self.bgLayer:addChild(self.layerTab2)
            end
            if self.layerTab1 then
              self.layerTab1:setPosition(ccp(999333,0))
              self.layerTab1:setVisible(false)
            end
            if self.layerTab2 then
              self.acTab2:updateUI()
              self.layerTab2:setPosition(ccp(0,0))
              self.layerTab2:setVisible(true)
            end
          end
        end
    end
    socketHelper:lphm_refresh(realSwitchSubTab)
end

function acLphmDialog:fastTick()
    if self.acTab1 and self.acTab1.fastTick then
        self.acTab1:fastTick()
    end
end

function acLphmDialog:tick()
  local vo=acLphmVoApi:getAcVo()
    if activityVoApi:isStart(vo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
        if self then
            self:close()
            do return end
        end
    else
        if self.acTab1 and self.acTab1.tick then
          self.acTab1:tick()
        end
    end
end
function acLphmDialog:dispose()
  self.layerTab1=nil
  self.layerTab2=nil
end
