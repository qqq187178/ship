acQgjzDialog=commonDialog:new()
function acQgjzDialog:new()
    local nc={
        layerTab1=nil,
        layerTab2=nil,
    
        acTab1=nil,
        acTab2=nil,
        btnLayerNum=11,
    }
    setmetatable(nc,self)
    self.__index=self
    G_ap("public/acqgjz", 1)
    G_ap("public/acPjdhk", 1)
    G_ap("public/acDouble112018", 1)
    G_ap("public/acHeroelection", 1)
    G_ap("boatImage/mainUi/activity/acMonthlysign")
    local vo=acQgjzVoApi:getAcVo()
    if vo and vo.appear then
        if vo.appear == 6 then
            G_ap("public/acQgjz/acQgjzImages6")
            require "luascript/script/game/scene/gamedialog/activityAndNote/acQgjzTab1_v6"
            require "luascript/script/game/scene/gamedialog/activityAndNote/acQgjzTab2_v6"
        elseif vo.appear >= 4 then
            require "luascript/script/game/scene/gamedialog/activityAndNote/acQgjzTab1_v4"
            require "luascript/script/game/scene/gamedialog/activityAndNote/acQgjzTab2_v4"
        end
    end

    return nc
end

function acQgjzDialog:resetTab()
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

function acQgjzDialog:initTableView()
    local vo=acQgjzVoApi:getAcVo()
    if vo and vo.appear and vo.appear >= 4 then
        if self.panelLineBg then
          self.panelLineBg:setVisible(false)
        end
    end

    self:tabClick(0,false)    
end

function acQgjzDialog:tabClick(idx,isEffect)
    if(isEffect)then
      PlayEffect(audioCfg.mouseClick)
    end

    local vo=acQgjzVoApi:getAcVo()
    local function realSwitchSubTab(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.qgjz then
            acQgjzVoApi:updata(sData.data.qgjz) 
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
                    if vo and vo.appear then
                        if vo.appear == 6 then
                        self.acTab1=acQgjzTab1_v6:new()
                        elseif vo.appear >= 4 then
                        self.acTab1=acQgjzTab1_v4:new()
                        end
                    else
                        self.acTab1=acQgjzTab1:new()
                    end
                    self.layerTab1=self.acTab1:init(self.layerNum)
                    self.bgLayer:addChild(self.layerTab1)
                end
                if self.layerTab1 then
                    self.acTab1:updateUI()
                    self.layerTab1:setPosition(ccp(0,0))
                    self.layerTab1:setVisible(true)
                end
                if self.layerTab2 then
                    self.layerTab2:setPosition(ccp(999333,0))
                    self.layerTab2:setVisible(false)
                end
            elseif(idx==1)then
                if(self.acTab2==nil)then
                    if vo and vo.appear then
                        if vo.appear == 6 then
                        self.acTab2=acQgjzTab2_v6:new()
                        elseif vo.appear >= 4 then
                        self.acTab2=acQgjzTab2_v4:new()
                        end
                    else
                        self.acTab2=acQgjzTab2:new()
                    end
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
    socketHelper:qgjz_refresh(realSwitchSubTab)
end

function acQgjzDialog:update()
    if self.acTab1 and self.acTab1.updateUI then
        self.acTab1:updateUI()
    end
end

function acQgjzDialog:fastTick()
    if self.acTab1 and self.acTab1.fastTick then
        self.acTab1:fastTick()
    end
end

function acQgjzDialog:tick()
    local vo=acQgjzVoApi:getAcVo()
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
function acQgjzDialog:dispose()
    for i=1,2 do
		if (self["acTab"..i]~=nil and self["acTab"..i].dispose) then
			self["acTab"..i]:dispose()
		end
	end
    self.acTab1 = nil
    self.acTab2 = nil
    self.layerTab1=nil
    self.layerTab2=nil

    local vo=acQgjzVoApi:getAcVo()
    if vo and vo.appear == 6 then
        G_rp("public/acQgjz/acQgjzImages6")
    end
    G_rp("public/acqgjz", 1)
    G_rp("public/acPjdhk", 1)
    G_rp("public/acDouble112018", 1)
    G_rp("public/acHeroelection", 1)
    G_rp("boatImage/mainUi/activity/acMonthlysign")
end