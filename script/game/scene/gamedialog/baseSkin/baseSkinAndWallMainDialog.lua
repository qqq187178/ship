-- 调试开关
local BASE_SKIN_DEBUG = false
local baseSkinAndWallDialogDebugHelper = nil

baseSkinAndWallMainDialog=commonDialog:new()

function baseSkinAndWallMainDialog:new(selectIndex)
    local nc={
        layerTab1=nil,
        layerTab2=nil,
        layerTab3=nil,
        layerTab4=nil,

        acTab1=nil,
        acTab2=nil,
        acTab3=nil,
        acTab4=nil,

        initTs = nil,
        useResetTabNew = 1,
    }
    setmetatable(nc,self)
    self.__index=self
    self.selecteIndex = selectIndex or 0
    self.btnLayerNum = 100
    self.btnTouchNum = 5
    G_ap("public/allianceDomain/allianceDomainImage2")
    G_ap("public/daily_task_image_2016")
    G_ap("public/buildSkinUI")
   
    return nc
end

-- function baseSkinAndWallMainDialog:resetTab()
--     local index=0
--     for k,v in pairs(self.allTabs) do
--         local  tabBtnItem=v
--         if index==0 then
--             tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+20,self.bgSize.height-tabBtnItem:getContentSize().height/2-75)
--         else
--             tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+24+tabBtnItem:getContentSize().width,self.bgSize.height-tabBtnItem:getContentSize().height/2-75)
--         end
--         if index==self.selectedTabIndex then
--             tabBtnItem:setEnabled(false)
--         end
--         index=index+1
--     end
-- end

function baseSkinAndWallMainDialog:initTableView()
    self.mainBgSp = G_addSp(self.bgLayer,ccp(G_SW*0.5, G_SH-80),"build_skin_ui_top_bkg.jpg",{anchorCcp = ccp(0.5,1), childNum=0, layerNum=self.layerNum, touchNum=4, callFun=function()end})
    self.tvTitleBg=G_addSp(self.bgLayer,ccp(G_SW*0.5, G_SH-80-G_getH(self.mainBgSp)+45),"build_skin_ui_title_bkg.png",{anchorCcp = ccp(0.5,1)})
    G_addSp(self.bgLayer,ccp(G_SW*0.5, 0),"build_skin_ui_bottom_bkg.png",{anchorCcp = ccp(0.5,0), childNum = 0, layerNum=self.layerNum, touchNum=4, callFun=function()end})
    self.skinTitleLb=G_addLb(self.tvTitleBg, G_getC(self.tvTitleBg), getlocal("baseSkin_skin"), 22, {anchorCcp=ccp(0.5,0.5)})

    if self.panelLineBg then
         self.panelLineBg:setVisible(false)
    end
    
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self:tabClick(self.selecteIndex)
end

function baseSkinAndWallMainDialog:tabClick(idx,isEffect)
    if isEffect==false then
    else
        PlayEffect(audioCfg.mouseClick)
    end
    if idx == 1 then
        if base.baseWallSwitch == 0 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("funcWillOpen"),30)
            self.allTabs[2]:setEnabled(true)
            do return end
        end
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

function baseSkinAndWallMainDialog:hideTabAll()
    for i=1,self:getTabNum() do
        if self then
            local tab = self["acTab"..i]
            if baseSkinAndWallDialogDebugHelper and tab then
                baseSkinAndWallDialogDebugHelper:hideDialogDebugPanel(tab)
            end

            if (self["layerTab"..i]~=nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end
function baseSkinAndWallMainDialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType==nil then
        tabType=1
    end
    local function reqCallFunc(rankInfo)
        self:switchTab(tabType)
    end
    local realTabType = self:getRealTabType(tabType) 
    if realTabType == 1 then
        reqCallFunc()
    elseif realTabType == 2 then
        if self.initTs == nil then
            self.initTs = true
            baseWallVoApi:getBaseWallData(reqCallFunc)
        else
            reqCallFunc()
        end
    elseif realTabType == 3 then
        baseMoveVoApi:requestGetData(reqCallFunc, true)
    elseif realTabType == 4 then
        tradeWarVoApi:requestInitData(reqCallFunc)
    end
end

-- 根据页签总数和开关判断对应的页签显示什么
function baseSkinAndWallMainDialog:getRealTabType(tabType)
    if tabType < 3 then
        return tabType
    else
        if self:getTabNum() == 3 then
            if tabType == 3 and baseMoveVoApi:checkOpen() == false and tradeWarVoApi:checkOpen() == true then
                return 4
            end
            return tabType
        elseif self:getTabNum() == 4 then
            return tabType
        end
    end
    return tabType
end

function baseSkinAndWallMainDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end
    local realTabType = self:getRealTabType(tabType) 
    if self["acTab"..tabType]==nil then
        local tab
        if(realTabType==1)then
            require "luascript/script/game/scene/gamedialog/baseSkin/baseSkinDialog"
            tab=baseSkinDialog:new()
        elseif realTabType==2 then
            require "luascript/script/game/scene/gamedialog/baseSkin/baseWallDialog"
            tab=baseWallDialog:new()
        elseif realTabType == 3 then
            require "luascript/script/game/scene/gamedialog/baseSkin/baseMoveSkinTab"
            tab=baseMoveSkinTab:new()
        elseif realTabType == 4 then
            require "luascript/script/game/scene/gamedialog/baseSkin/tradeWarSkinTab"
            tab=tradeWarSkinTab:new()
        end
        local previewCfgHelper = require "luascript/script/componet/baseSkinAndWallPreviewCfg"
        previewCfgHelper:patchLoadedDialogs()
        if BASE_SKIN_DEBUG == true then
            baseSkinAndWallDialogDebugHelper = require "luascript/script/componet/baseWallAndSkinDebug"
            baseSkinAndWallDialogDebugHelper:patchLoadedDialogs()
        end

        self["acTab"..tabType]=tab
        self["layerTab"..tabType]=tab:init(self.layerNum,self)
        self.bgLayer:addChild(self["layerTab"..tabType])
    end
    for i=1,self:getTabNum() do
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
    local titleArr = {
        getlocal("baseSkin_skin"),
        getlocal("base_wall_tab"),
        getlocal("baseMove_subTitle"),
        getlocal("tradeWar_skinTitle"),
    }
    self.skinTitleLb:setString(titleArr[realTabType])
end

function baseSkinAndWallMainDialog:tick()
    -- if self:checkCanRefresh() == false then
    --     do return end
    -- end
    -- for i=1,self:getTabNum() do
    --     if self["acTab"..i] ~= nil and self["acTab"..i].tick ~= nil then
    --         self["acTab"..i]:tick()
    --     end
    -- end
end

function baseSkinAndWallMainDialog:getTabNum()
    local bRet = 2
    if baseMoveVoApi:checkOpen() == true then
        bRet = bRet + 1
    end
    if tradeWarVoApi:checkOpen() == true then
        bRet = bRet + 1
    end 
    return bRet
end

function baseSkinAndWallMainDialog:update()
    if self and self.bgLayer then
        for i=1,self:getTabNum() do
            if self["acTab"..i]~=nil and self["acTab"..i].updateUI then
                self["acTab"..i]:updateUI()
            end
        end
    end
end

function baseSkinAndWallMainDialog:dispose()
    G_rp("public/allianceDomain/allianceDomainImage2")
    G_rp("public/daily_task_image_2016")
    G_rp("public/buildSkinUI")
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

    self.initTs = nil
end
