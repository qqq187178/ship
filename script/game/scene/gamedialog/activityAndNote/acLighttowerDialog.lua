acLighttowerDialog=commonDialog:new()

function acLighttowerDialog:new()
    local nc={
        layerTab1=nil,
        layerTab2=nil,

        rtTab1=nil,
        rtTab2=nil,

        btnLayerNum=11,
    }
    setmetatable(nc,self)
    self.__index=self

    G_ap("public/acLightTower/acLightTowerImages")
    
    -- require "luascript/script/game/scene/gamedialog/activityAndNote/acLighttowerTab1"
    -- require "luascript/script/game/scene/gamedialog/activityAndNote/acLighttowerTab1_v2"
    require "luascript/script/game/scene/gamedialog/activityAndNote/acLighttowerTab1New"
    require "luascript/script/game/scene/gamedialog/activityAndNote/acLighttowerTab2"
   
    return nc
end

-- function acLighttowerDialog:doUserHandler()
--     self:showActivityBg(175)
-- end

function acLighttowerDialog:resetTab()
    local index=0
    for k,v in pairs(self.allTabs) do
         local  tabBtnItem=v
         if index==0 then
          tabBtnItem:setPosition(G_SW/2-150,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
         elseif index==1 then
          tabBtnItem:setPosition(G_SW/2+150,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
         end
         if index==self.selectedTabIndex then
             tabBtnItem:setEnabled(false)
         end 
         index=index+1
    end
    self.selectedTabIndex = 0
end

function acLighttowerDialog:resetForbidLayer()
    if self and self.selectedTabIndex and self.topforbidSp and self.bottomforbidSp then
        if (self.selectedTabIndex==1) then
            self.topforbidSp:setPosition(ccp(0,self.bgLayer:getContentSize().height-175+70))
            self.topforbidSp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width, 175+70))
            self.bottomforbidSp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width, 165))
        elseif (self.selectedTabIndex==0) then
            self.topforbidSp:setContentSize(CCSizeMake(0, 0))
            self.bottomforbidSp:setContentSize(CCSizeMake(0, 0))
        end
    end
end

function acLighttowerDialog:initTableView()
    self.panelLineBg:setVisible(false)
    self.specialTabBtn:setTouchPriority(-(self.layerNum-1)*20-9)

    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    local function callBack(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-10,self.bgLayer:getContentSize().height-85-120),nil)
    self.tv:setPosition(ccp(30,165))

    self:tabClick(0)
end

function acLighttowerDialog:tabClick(idx,isEffect)
    if isEffect==false then
    else
        PlayEffect(audioCfg.mouseClick)
    end
    local function realSwitchSubTab(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.lighttower then
            acLighttowerVoApi:updata(sData.data.lighttower)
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
    end
    if idx==0 then
        socketHelper:getLighttowerInfo(realSwitchSubTab)
    elseif idx==1 then
        socketHelper:getLighttowerShoplist(realSwitchSubTab)
    end
end

function acLighttowerDialog:hideTabAll()
    for i=1,2 do
        if self then
            if (self["layerTab"..i]~=nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end
function acLighttowerDialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType==nil then
        tabType=1
    end
    self:switchTab(tabType)
end

function acLighttowerDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end
   	if self["rtTab"..tabType]==nil then
   		local tab
   		if(tabType==1)then
            local vo=acLighttowerVoApi:getAcVo()
            -- if vo.version and (vo.version==1 or vo.version==3 or vo.version==5) then
            --     tab=acLighttowerTab1:new()
            -- else
            --     tab=acLighttowerTab1_v2:new()
            -- end
            tab=acLighttowerTab1New:new()
	   	elseif(tabType==2)then
	   		tab=acLighttowerTab2:new()
	   	end
	   	self["rtTab"..tabType]=tab
	   	self["layerTab"..tabType]=tab:init(self.layerNum,self)
	   	self.bgLayer:addChild(self["layerTab"..tabType],10)
   	end
    for i=1,2 do
    	if(i==tabType)then
    		if(self["layerTab"..i]~=nil)then
    			self["layerTab"..i]:setPosition(ccp(0,0))
    			self["layerTab"..i]:setVisible(true)
                if self["rtTab"..tabType].updateUI then
                    self["rtTab"..tabType]:updateUI()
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

function acLighttowerDialog:update()
    print("updateUI_11111111")
    if self.rtTab1 and self.rtTab1.updateUI then
        self.rtTab1:updateUI()
    end
    if self.rtTab2 and self.rtTab2.updateUI then
        self.rtTab2:updateUI()
    end
end

function acLighttowerDialog:tick()
    if acLighttowerVoApi:isEnd()==true then
        self:close()
        do return end
    end
    if acLighttowerVoApi:isToday()==false then
        self:update()
        local vo=acLighttowerVoApi:getAcVo()
        if vo and vo.t then
            vo.t=G_getWeeTs(base.serverTime)
        end
    end
end

function acLighttowerDialog:dispose()
    G_rp("public/acLightTower/acLightTowerImages")
    if self.rtTab1 then
        self.rtTab1:dispose()
    end
    if self.rtTab2 then
        self.rtTab2:dispose()
    end

    self.layerTab1=nil
    self.layerTab2=nil
    self.layerTab3=nil
    
    self.rtTab1=nil
    self.rtTab2=nil
end
