acCszxDialog = commonDialog:new()

function acCszxDialog:new(callBack)
    local nc={
        layerTab1=nil,
        layerTab2=nil,

        acTab1=nil,
        acTab2=nil,

        callback=callBack,
    }
    setmetatable(nc,self)
    self.__index=self

    G_ap("public/acCszx/acCszx")
   
    return nc
end


function acCszxDialog:resetTab()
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
    self.specialTabBtn:setTouchPriority(-(self.layerNum)*20-4)
end

function acCszxDialog:initTableView()
    self.initTab1 = false
    self.initTab2 = false
    local function callback(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true and sData.data.cszx then
            acCszxVoApi:updateData(sData.data.cszx)
            self:initTitle()
            self:tabClick(0)
        end
    end
    socketHelper:cszx_refresh(callback)
end

function acCszxDialog:initTitle()
    self.panelLineBg:setVisible(false)
    self.redPoint = G_addSp(self.bgLayer,ccp(G_SW-50,G_SH-100),"newNumBg.png",{anchorCcp=ccp(0.5,0.5)})
    self.redPoint:setVisible(acCszxVoApi:canReward())
end

function acCszxDialog:tabClick(idx,isEffect)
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

function acCszxDialog:hideTabAll()
    for i=1,2 do
        if self then
            if (self["layerTab"..i]~=nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end

function acCszxDialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType==nil then
        tabType=1
    end
    self:switchTab(tabType)
end
function acCszxDialog:switchTab(tabType)
    require("luascript/script/game/scene/gamedialog/activityAndNote/acCszxTab1")
    require("luascript/script/game/scene/gamedialog/activityAndNote/acCszxTab2")
    if tabType==nil then
        tabType=1
    end
    if self["acTab"..tabType]==nil then
      local tab
      if(tabType==1)then
        tab=acCszxTab1:new()
      elseif(tabType==2)then
        tab=acCszxTab2:new()
      end
      self["acTab"..tabType]=tab
      self["layerTab"..tabType]=tab:init(self.layerNum,self)
      if tabType == 1 then
        self.initTab1 = true
      else
        self.initTab2 = true
      end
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


function acCszxDialog:dispose()
    G_rp("public/acCszx/acCszx")
    for i=1,2 do
		if (self["acTab"..i]~=nil and self["acTab"..i].dispose) then
			self["acTab"..i]:dispose()
		end
	end
    self.acTab1 = nil
    self.acTab2 = nil
    self.layerTab1 = nil
    self.layerTab2 = nil
end