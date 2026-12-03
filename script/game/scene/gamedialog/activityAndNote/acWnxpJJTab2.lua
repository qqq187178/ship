acWnxpJJTab2={}

function acWnxpJJTab2:new()
    local nc = {
        layerTab1=nil,
        layerTab2=nil,

        acTab1=nil,
        acTab2=nil,
    }
    setmetatable(nc, self)
	self.__index=self
	return nc
end	

function acWnxpJJTab2:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    -- 页签按钮
    local tabArr = {getlocal("ac_wnxp_tab2_v9_tb1"),getlocal("ac_wnxp_tab2_v9_tb2")}
	self:initTabBtn(tabArr)
    return self.bgLayer
end

function acWnxpJJTab2:initTabBtn(tabArr)
	self.allTabs={}
	local tabBtn=CCMenu:create()
	local tabNum = SizeOfTable(tabArr)
	self.allTabNum = tabNum

    local btnW1= 295
    local midW1= 6
    local sx = btnW1 / 2 + 25
	local tabPosY = G_SH - 178
	for k,v in pairs(tabArr) do
		local function tabClick()
			return self:tabClick(k)
		end
        local tabBtnItem = CCMenuItemImage:create("newUI_tab_blue1_2.png","newUI_tab_blue1_1.png","newUI_tab_blue1_1.png")
        tabBtnItem:setAnchorPoint(CCPointMake(0.5, 0.5))
        tabBtnItem:registerScriptTapHandler(tabClick)
        tabBtnItem:setPosition(ccp(sx + (k-1)*(btnW1 + midW1), tabPosY))
        tabBtn:addChild(tabBtnItem)
        self.allTabs[k]=tabBtnItem

        local lb=GetTTFLabelWrap(v,G_getLS(20,16),CCSizeMake(tabBtnItem:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        lb:setPosition(CCPointMake(tabBtnItem:getContentSize().width/2,tabBtnItem:getContentSize().height/2))
        lb:setTag(k)
        tabBtnItem:addChild(lb)
	end
	tabBtn:setTouchPriority(-(self.layerNum-1)*20-8)
	tabBtn:setPosition(ccp(0,0))
	self.bgLayer:addChild(tabBtn, 3)

    if self.selectedTabIndex then
		self:tabClick(self.selectedTabIndex)
	else
		self:tabClick(1)
	end
end

function acWnxpJJTab2:tabClick(idx, isEffect)
    if isEffect==false then
    else
        PlayEffect(audioCfg.mouseClick)
    end
	for k,v in pairs(self.allTabs) do
        if k==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
        else
            v:setEnabled(true)
        end
    end
	self:getDataByIdx(idx)
end

function acWnxpJJTab2:getDataByIdx(tabType)
    if tabType == nil then
        tabType = 1
    end
    local function reqCallFunc(data)
        self:switchTab(tabType)
    end
	reqCallFunc()
end

function acWnxpJJTab2:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end
    if self["acTab"..tabType]==nil then
      local tab
      if(tabType==1)then
        require "luascript/script/game/scene/gamedialog/activityAndNote/acWnxpJJTab2_1"
        tab=acWnxpJJTab2_1:new()
      else
        require "luascript/script/game/scene/gamedialog/activityAndNote/acWnxpJJTab2_2"
        tab=acWnxpJJTab2_2:new()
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

function acWnxpJJTab2:dispose()
    if self.acTab1 then
        self.acTab1:dispose()
    end
    if self.acTab2 then
        self.acTab2:dispose()
    end
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
