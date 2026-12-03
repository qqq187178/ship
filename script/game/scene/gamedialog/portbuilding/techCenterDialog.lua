techCenterDialog=commonDialog:new()

function techCenterDialog:new(bid,layerNum,isShowPoint,taskFinishNeedLv)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.bid=bid
    self.layerNum=layerNum

    self.acTab1=nil
    self.acTab2=nil
    self.layerTab1=nil
    self.layerTab2=nil

    require "luascript/script/componet/buildCommon3"
    require "luascript/script/game/scene/gamedialog/portbuilding/techCenterTab2"
  return nc
end

--设置或修改每个Tab页签
function techCenterDialog:resetTab()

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
end

--设置对话框里的tableView
function techCenterDialog:initTableView()
    if littleHelperGuide and littleHelperGuide.isGuiding then
        littleHelperGuide:toNextStep()
    end

    
    self:tabClick(0,false)
end

function techCenterDialog:gotoTab1()
    self:tabClick(0,false)
end

function techCenterDialog:tabClick(idx,isEffect)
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
        self.acTab1=buildCommon3:new(20, 60)
        self.layerTab1=self.acTab1:init(self.layerNum,self.bid)
        self.bgLayer:addChild(self.layerTab1)
      end
      if self.layerTab1 then
        self.layerTab1:setPosition(ccp(0,0))
        self.layerTab1:setVisible(true)
      end
      if self.layerTab2 then
        self.layerTab2:setPosition(ccp(999333,0))
        self.layerTab2:setVisible(false)
      end
    elseif(idx==1)then
      if(self.acTab2==nil)then
        local function gotoTab1()
            self:gotoTab1()
        end
        self.acTab2=techCenterTab2:new()
        self.layerTab2=self.acTab2:init(self.layerNum, gotoTab1)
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

function techCenterDialog:tick()
    if self.acTab1 and self.acTab1.tick then
        self.acTab1:tick()
    end
    if self.acTab2 and self.acTab2.tick then
        self.acTab2:tick()
    end
end

function techCenterDialog:dispose()
    if self.acTab1 then
        self.acTab1:dispose()
        self.acTab1=nil
        self.layerTab1=nil
    end
    if self.acTab2 then
        self.acTab2:dispose()
        self.acTab2=nil
        self.layerTab2=nil
    end
end



