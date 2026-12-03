acRecruitDialog=commonDialog:new()

function acRecruitDialog:new()
    local nc={
        layerTab1=nil,
        layerTab2=nil,
        layerTab3=nil,

        acTab1=nil,
        acTab2=nil,
        acTab3=nil,
    }
    setmetatable(nc,self)
    self.__index=self
   
    return nc
end

function acRecruitDialog:showDialog(layerNum)
    local function ttcallFun(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            local acVo = dailyActivityVoApi:getActivityVo("recruit")
            acVo:updateSpecialData(sData.data.recruit)

            CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
            CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acpfzm.plist")
            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acXyjl.plist")
            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acDjjy.plist")
            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acFqdzz.plist")
            CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
            CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

            require "luascript/script/game/scene/gamedialog/activityAndNote/acPfzmBuyDialog"
            require "luascript/script/game/scene/gamedialog/activityAndNote/acRecruitTab1"
            require "luascript/script/game/scene/gamedialog/activityAndNote/acRecruitTab2"
            require "luascript/script/game/scene/gamedialog/activityAndNote/acRecruitTab3"
            require "luascript/script/game/scene/gamedialog/activityAndNote/acRecruitPanel1"
            require "luascript/script/game/scene/gamedialog/activityAndNote/acRecruitPanel2"
            local td = acRecruitDialog:new()
            local tabTb={}
            if sData.data.recruit.agree and sData.data.recruit.agree==1 then
                tabTb = {getlocal("ac_recruit_tab1"), getlocal("ac_recruit_tab2"), getlocal("ac_recruit_tab3")}
            else
                tabTb = {getlocal("ac_recruit_tab1"), getlocal("ac_recruit_tab3")}
            end
            local dialog = td:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabTb,nil,nil,getlocal("activity_recruit_title"),true,layerNum + 1)
            sceneGame:addChild(dialog,layerNum)
        end
    end
    socketHelper:recruit_init(ttcallFun)
end

function acRecruitDialog:resetTab()
    local index=0
    
    local vo=acRecruitVoApi:getAcVo()
    if vo.agree and vo.agree==1 then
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
    else
        for k,v in pairs(self.allTabs) do
             local  tabBtnItem=v

             if index==0 then
              tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+20,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
             elseif index==1 then
              tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+24+tabBtnItem:getContentSize().width,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
             end

             if index==self.selectedTabIndex then
                 tabBtnItem:setEnabled(false)
             end
             index=index+1
        end
    end
end

function acRecruitDialog:initTableView()
    if self.panelLineBg then
        self.panelLineBg:setScale(1.03)
    end
    self:tabClick(0)
end

function acRecruitDialog:tabClick(idx,isEffect)
    if isEffect==false then
    else
        PlayEffect(audioCfg.mouseClick)
    end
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

function acRecruitDialog:hideTabAll()
    for i=1,3 do
        if self then
            if (self["layerTab"..i]~=nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end
function acRecruitDialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType==nil then
        tabType=1
    end
    self:switchTab(tabType)
end

function acRecruitDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end
    if self["acTab"..tabType]==nil then
      local tab
      if(tabType==1)then
        tab=acRecruitTab1:new()
      elseif(tabType==2)then
        local vo=acRecruitVoApi:getAcVo()
        if vo.agree and vo.agree==1 then
            tab=acRecruitTab2:new()
        else
            tab=acRecruitTab3:new()
        end
        
      else
        tab=acRecruitTab3:new()
      end
      self["acTab"..tabType]=tab
      self["layerTab"..tabType]=tab:init(self.layerNum,self)
      self.bgLayer:addChild(self["layerTab"..tabType],10)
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
end

function acRecruitDialog:tick()
    if base.recruit==0 then
        self:close()
        do return end
    end
    if self and self.bgLayer then
        for i=1,3 do
            if self["acTab"..i]~=nil and self["acTab"..i].tick then
                self["acTab"..i]:tick()
            end
        end
    end
end

function acRecruitDialog:update()
    if self.acTab1 then
        self.acTab1:updateUI()
    end
end

function acRecruitDialog:refreshIconTipVisible()
end

function acRecruitDialog:dispose()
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
end
