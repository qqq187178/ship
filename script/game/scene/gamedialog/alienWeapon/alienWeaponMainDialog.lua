alienWeaponMainDialog=commonDialog:new()

function alienWeaponMainDialog:new(tab,goBackStone)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    
    self.tab1=nil
    self.tab2=nil
    self.tab3=nil

    self.layerTab1=nil
    self.layerTab2=nil
    self.layerTab3=nil

    self.selectedTabIndex = tab

    self.goBackStone = goBackStone

    spriteController:addPlist("public/alienWeapon/alienWeaponImage.plist")
    spriteController:addTexture("public/alienWeapon/alienWeaponImage.pvr.ccz")
    return nc
end

function alienWeaponMainDialog:resetTab()
    local index=0
    for k,v in pairs(self.allTabs) do
        local  tabBtnItem=v

        if index==0 then
            tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+20,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
        elseif index==1 then
            tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+24+tabBtnItem:getContentSize().width,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
        else
            tabBtnItem:setPosition(521,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
        end
        if index==self.selectedTabIndex then
            tabBtnItem:setEnabled(false)
        end
        index=index+1
    end
    self:tabClick(self.selectedTabIndex,false)
end


function alienWeaponMainDialog:tabClick(idx,isEffect)
    if isEffect==false then
    else
        PlayEffect(audioCfg.mouseClick)
    end
    local function tabClick2()
        for k,v in pairs(self.allTabs) do
            if v:getTag()==idx then
                v:setEnabled(false)
                self.selectedTabIndex=idx
                self:switchTab(idx+1)
            else
                v:setEnabled(true)
            end
        end
        self:resetForbidLayer()
    end

    local request = alienWeaponVoApi:checkIfWearChanged()
    if request == true then
        local function onConfirm()
            local function updateWearCallBack()
                self:refresh(2)
            end
            alienWeaponVoApi:updateWear(updateWearCallBack)
            -- self:refresh(1)
            tabClick2()
        end
        local function onCancel()
            alienWeaponVoApi:resetWear()
            self:refresh(1)
            tabClick2()
        end
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("alienWeapon_saveWearSure"),nil,self.layerNum+1,nil,nil,onCancel)
    else
        tabClick2()
    end

    
end

function alienWeaponMainDialog:resetForbidLayer()
    if self and self.selectedTabIndex and self.topforbidSp and self.bottomforbidSp then
        if (self.selectedTabIndex==0) then
            self.topforbidSp:setPosition(ccp(0,self.bgLayer:getContentSize().height-170))
            self.topforbidSp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width, 200))
            self.bottomforbidSp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width, 30))
            --self.topforbidSp:setOpacity(180)
            --self.bottomforbidSp:setOpacity(180)
        elseif (self.selectedTabIndex==1) then
            self.topforbidSp:setContentSize(CCSizeMake(0, 0))
            self.bottomforbidSp:setContentSize(CCSizeMake(0, 0))
        end
    end
end

function alienWeaponMainDialog:switchTab(type)
    if type==1 then
        if self.layerTab1 == nil then
            require "luascript/script/game/scene/gamedialog/alienWeapon/alienWeaponMainTab1"
            self.tab1 = alienWeaponMainTab1:new()
            self.layerTab1 = self.tab1:init(self.layerNum, self)
            self.bgLayer:addChild(self.layerTab1)
        else
            self.layerTab1:setPosition(ccp(0,0))
            self.layerTab1:setVisible(true)
        end

        if self.layerTab2 then
            self.layerTab2:setPosition(ccp(999999,0))
            self.layerTab2:setVisible(false)
        end
        if self.layerTab3 then
            self.layerTab3:setPosition(ccp(999999,0))
            self.layerTab3:setVisible(false)
        end
    elseif type==2 then
        if self.layerTab2 == nil then
            require "luascript/script/game/scene/gamedialog/alienWeapon/alienWeaponMainTab2"
            self.tab2 = alienWeaponMainTab2:new()
            self.layerTab2 = self.tab2:init(self.layerNum, self)
            self.bgLayer:addChild(self.layerTab2)
        else
            self.layerTab2:setPosition(ccp(0,0))
            self.layerTab2:setVisible(true)
        end

        if self.layerTab1 then
            self.layerTab1:setPosition(ccp(999999,0))
            self.layerTab1:setVisible(false)
        end
        if self.layerTab3 then
            self.layerTab3:setPosition(ccp(999999,0))
            self.layerTab3:setVisible(false)
        end
        if(otherGuideMgr.isGuiding and otherGuideMgr.curStep and otherGuideMgr.curStep==17)then
            otherGuideMgr:toNextStep(18)
        end
    elseif type==3 then
        if self.layerTab3 == nil then
            require "luascript/script/game/scene/gamedialog/alienWeapon/alienWeaponMainTab3"
            self.tab1 = alienWeaponMainTab3:new()
            self.layerTab3 = self.tab1:init(self.layerNum, self)
            self.bgLayer:addChild(self.layerTab3)
        else
            self.layerTab3:setPosition(ccp(0,0))
            self.layerTab3:setVisible(true)
        end

        if self.layerTab1 then
            self.layerTab1:setPosition(ccp(999999,0))
            self.layerTab1:setVisible(false)
        end
        if self.layerTab2 then
            self.layerTab2:setPosition(ccp(999999,0))
            self.layerTab2:setVisible(false)
        end
    end
end

--refreshType 1 进阶或升级或只是刷新 2 碎片合成 3 武器分解
function alienWeaponMainDialog:refresh(refreshType)
    if self.tab1 and (refreshType == 1 or refreshType == 2 or refreshType == 3) then
        self.tab1:refresh()
    end

    if self.tab2 and refreshType == 1 then
        self.tab2:refresh()
    end
end

function alienWeaponMainDialog:close(hasAnim)
    local request = alienWeaponVoApi:checkIfWearChanged()
    if request == true then
        local function onConfirm()
            alienWeaponVoApi:updateWear()
        end
        local function onCancel()
            alienWeaponVoApi:resetWear()
            self:close2(hasAnim)
        end
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("alienWeapon_saveWearSure"),nil,self.layerNum+1,nil,nil,onCancel)
    else
        self:close2(hasAnim)
    end

end


function alienWeaponMainDialog:dispose()
    if self.tab1 then
        self.tab1:dispose()
        self.tab1=nil
    end
    if self.tab2 then
        self.tab2:dispose()
        self.tab2=nil
    end
    if self.tab3 then
        self.tab3:dispose()
        self.tab3=nil
    end

    self.layerTab1=nil
    self.layerTab2=nil
    self.layerTab3=nil

    if self.goBackStone==true and alienWeaponStoneVoApi:checkFuncOpen()==true then
        alienWeaponStoneVoApi:showAlienStoneDialog(self.layerNum)
    end
    self.goBackStone = nil

    spriteController:removePlist("public/alienWeapon/alienWeaponImage.plist")
    spriteController:removeTexture("public/alienWeapon/alienWeaponImage.pvr.ccz")
end
