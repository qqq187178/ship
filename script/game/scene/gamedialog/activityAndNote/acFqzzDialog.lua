acFqzzDialog = commonDialog:new()

function acFqzzDialog:new(callBack)
    local nc={
        layerTab1=nil,
        layerTab2=nil,

        acTab1=nil,
        acTab2=nil,

        callback=callBack,
    }
    setmetatable(nc,self)
    self.__index=self

    self.centerShipType = acFqzzVoApi:getCenterShipType()

    G_ap("public/acFqzz/acFqzzImage")
    local vo = acFqzzVoApi:getAcVo()
    local cfg = vo.acCfg
    if cfg.version == 1 then
        G_ap("public/acFqzz/acFqzzImage_box"..self.centerShipType)
    end
    if cfg.version == 2 then
        G_ap("public/acFqzz/acFqzzImage_box_v2")
    end
    if cfg.version == 3 then
        G_ap("public/acFqzz/acFqzzImage_box_v3_3")
    end
    self.btnLayerNum = 15
    
    return nc
end

function acFqzzDialog:resetTab()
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

function acFqzzDialog:initTableView()
    local function callback(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true and sData.data.fqzz then
            acFqzzVoApi:updateData(sData.data.fqzz)
            self:initTitle()
            self:tabClick(0)
        end
    end
    socketHelper:fqzz_refresh(callback)
end

function acFqzzDialog:initTitle()
    self.panelLineBg:setVisible(false)
    self.redPoint = G_addSp(self.bgLayer,ccp(G_SW-50,G_SH-100),"newNumBg.png",{anchorCcp=ccp(0.5,0.5)})
    self.redPoint:setVisible(acFqzzVoApi:canReward())
end

function acFqzzDialog:tabClick(idx,isEffect)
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

function acFqzzDialog:hideTabAll()
    for i=1,2 do
        if self then
            if (self["layerTab"..i]~=nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end

function acFqzzDialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType==nil then
        tabType=1
    end
    self:switchTab(tabType)
end
function acFqzzDialog:switchTab(tabType)
    require("luascript/script/game/scene/gamedialog/activityAndNote/acFqzzTab1")
    require("luascript/script/game/scene/gamedialog/activityAndNote/acFqzzTab2")
    if tabType==nil then
        tabType=1
    end
    if self["acTab"..tabType]==nil then
      local tab
      if(tabType==1)then
        tab=acFqzzTab1:new()
      elseif(tabType==2)then
        tab=acFqzzTab2:new()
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


function acFqzzDialog:dispose()
    G_rp("public/acFqzz/acFqzzImage")
    local vo = acFqzzVoApi:getAcVo()
    local cfg = vo.acCfg
    
    if cfg.version == 1 then
        G_rp("public/acFqzz/acFqzzImage_box"..self.centerShipType)
    end

    if cfg.version == 2 then
        G_rp("public/acFqzz/acFqzzImage_box_v2")
    end
end