acShcjDialog = commonDialog:new()

function acShcjDialog:new(callBack)
    local nc={
        layerTab1=nil,
        layerTab2=nil,

        acTab1=nil,
        acTab2=nil,

        callback=callBack,
    }
    setmetatable(nc,self)
    self.__index=self

    G_ap("public/acShcj/acShcj")
    self.btnLayerNum = 15
   
    return nc
end


function acShcjDialog:resetTab()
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

function acShcjDialog:initTableView()
    self.initTab1 = false
    self.initTab2 = false
    local function callback(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true and sData.data.shcj then
            acShcjVoApi:updata(sData.data.shcj)
            self:initTitle()
            self:tabClick(0)
        end
    end
    socketHelper:shcj_get(callback)
end

function acShcjDialog:initTitle()
    self.panelLineBg:setVisible(false)
    self.redPoint = G_addSp(self.bgLayer,ccp(G_SW/2-25,G_SH-100),"newNumBg.png",{anchorCcp=ccp(0.5,0.5),childNum=16})
    self.redPoint:setVisible(acShcjVoApi:canReward())
end

function acShcjDialog:tabClick(idx,isEffect)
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

function acShcjDialog:hideTabAll()
    for i=1,2 do
        if self then
            if (self["layerTab"..i]~=nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end

function acShcjDialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType==nil then
        tabType=1
    end
    self:switchTab(tabType)
end
function acShcjDialog:switchTab(tabType)
    require("luascript/script/game/scene/gamedialog/activityAndNote/acShcjTab1")
    require("luascript/script/game/scene/gamedialog/activityAndNote/acShcjTab2")
    if tabType==nil then
        tabType=1
    end
    if self["acTab"..tabType]==nil then
      local tab
      if(tabType==1)then
        tab=acShcjTab2:new()
      elseif(tabType==2)then
        tab=acShcjTab1:new()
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

function acShcjDialog:updateRp()
    self.redPoint:setVisible(acShcjVoApi:canReward())
end

function acShcjDialog:dispose()
    G_rp("public/acShcj/acShcj")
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