acSgshopDialog=commonDialog:new()

function acSgshopDialog:new(layerNum,gotTabIdx)
    require "luascript/script/game/scene/gamedialog/activityAndNote/acSgshopSellShowSureDialog"
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.layerNum=layerNum

    self.tab1 = nil
    self.tabLayer1 = nil
    self.tab2 = nil
    self.tabLayer2 = nil
    self.tab3 = nil
    self.tabLayer3 = nil
    self.gotTabIdx=gotTabIdx

    require "luascript/script/config/gameconfig/sgshopCfg"
    local vo=acSgshopVoApi:getAcVo()
    local cfg=sgshopCfg["cfg"..vo.version]
    vo:updateSpecialData(cfg)
    return nc
end

function acSgshopDialog:doUserHandler()
    self:showActivityBg(175)
end

function acSgshopDialog:resetTab()
    local index=0
    for k,v in pairs(self.allTabs) do
         local  tabBtnItem=v

         if index==0 then
         tabBtnItem:setPosition(119,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
         elseif index==1 then
         tabBtnItem:setPosition(320,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)

         elseif index==2 then
         tabBtnItem:setPosition(521,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
         end
         if index==self.selectedTabIndex then
             tabBtnItem:setEnabled(false)
         end
         index=index+1
    end
end

function acSgshopDialog:initTableView()
    self:tabClick(self.gotTabIdx or 0)
end

--点击tab页签 idx:索引
function acSgshopDialog:tabClick(idx)
    if newGuidMgr:isNewGuiding() then --新手引导
      do
          return
      end
    end
    PlayEffect(audioCfg.mouseClick)

    local function callFun()
        for k,v in pairs(self.allTabs) do
             if v:getTag()==idx then
                v:setEnabled(false)
                self.selectedTabIndex=idx
                -- self:doUserHandler()            
             else
                v:setEnabled(true)
             end
        end
        
        if idx==1 then

            if self.tabLayer2==nil then
                self.tab2=acSgshopTab2:new()
                self.tabLayer2=self.tab2:init(self.layerNum)
                self.bgLayer:addChild(self.tabLayer2)
            else
                self.tabLayer2:setVisible(true)
                 -- self.tab2.tv:updata()
            end
            
            
            if self.tabLayer1 ~= nil then
                self.tabLayer1:setVisible(false)
                self.tabLayer1:setPosition(ccp(10000,0))
            end
            if self.tabLayer3 ~= nil then
                self.tabLayer3:setVisible(false)
                self.tabLayer3:setPosition(ccp(10000,0))
            end
            
            if self.tab2.updateUI then
              self.tab2:updateUI()
            end
            self.tabLayer2:setPosition(ccp(0,0))        
        elseif idx==0 then
                
            if self.tabLayer2~=nil then
                self.tabLayer2:setPosition(ccp(999333,0))
                self.tabLayer2:setVisible(false)
            end
            if self.tabLayer3 ~= nil then
                self.tabLayer3:setVisible(false)
                self.tabLayer3:setPosition(ccp(10000,0))
            end
            
            if self.tabLayer1==nil then
                self.tab1=acSgshopTab1:new()
                self.tab1.dialog =self
                self.tabLayer1=self.tab1:init(self.layerNum)
                self.bgLayer:addChild(self.tabLayer1)
            else
                 self.tabLayer1:setVisible(true)
                 -- self.tab1:updata()
            end

            if self.tab1.updateUI then
              self.tab1:updateUI()
            end
            self.tabLayer1:setPosition(ccp(0,0))
        elseif idx==2 then
                
            if self.tabLayer2~=nil then
                self.tabLayer2:setPosition(ccp(999333,0))
                self.tabLayer2:setVisible(false)
            end
            if self.tabLayer1 ~= nil then
                self.tabLayer1:setVisible(false)
                self.tabLayer1:setPosition(ccp(10000,0))
            end

            local function gotoTab1()
              self:tabClick(1)
            end
            if self.tabLayer3==nil then
                self.tab3=acSgshopTab3:new()
                self.tabLayer3=self.tab3:init(self.layerNum,gotoTab1)
                self.bgLayer:addChild(self.tabLayer3)
            else
                 self.tabLayer3:setVisible(true)
                 -- self.tab1:updata()
            end

            if self.tab3.updateUI then
              self.tab3:updateUI()
            end
            self.tabLayer3:setPosition(ccp(0,0))
        end
    end

    local function getRawardCallback(fn,data)
        self.isReq=false
        local ret,sData = base:checkServerData(data)
        if ret==true then
            if sData and sData.data and sData.data.sgshop then
                if sData.data.sgshop then
                    acSgshopVoApi:getAcVo():updateSpecialData(sData.data.sgshop)
                end
                if sData.data.sgshop.buyshop then
                     acSgshopVoApi:setbuyShopNums(sData.data.sgshop.buyshop)
                end
                callFun()
            end
        end
    end
    socketHelper:sgshopPanicBuying(getRawardCallback,"getbuyShop")
end


function acSgshopDialog:tick()
  local vo=acSgshopVoApi:getAcVo()
    if activityVoApi:isStart(vo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
        if self then
            self:close()
            do return end
        end
    end
  if self and self.bgLayer and self.tab1 and self.tabLayer1 then 
    self.tab1:tick()
  end
  if self and self.bgLayer and self.tab2 and self.tabLayer2 then 
    self.tab2:tick()
  end
  if self and self.bgLayer and self.tab3 and self.tabLayer3 then 
    self.tab3:tick()
  end
end


function acSgshopDialog:update()
    if self.tab1 and self.tab1.updateUI then
      self.tab1:updateUI()
    end
    if self.tab2 and self.tab2.updateUI then
      self.tab2:updateUI()
    end
    if self.tab3 and self.tab3.updateUI then
      self.tab3:updateUI()
    end
end

function acSgshopDialog:dispose()
    if self.tab1~=nil then
        self.tab1:dispose()
    end
    if self.tab2~=nil then
        self.tab2:dispose()
    end
    if self.tab3~=nil then
        self.tab3:dispose()
    end
    self.tab1 = nil
    self.tabLayer1 = nil
    self.tab2 = nil
    self.tabLayer2 = nil
    self.tab3 = nil
    self.tabLayer3 = nil
    self.layerNum = nil
    self=nil
end