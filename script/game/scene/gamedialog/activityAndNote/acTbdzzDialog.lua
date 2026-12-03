acTbdzzDialog=commonDialog:new()

function acTbdzzDialog:new(layerNum)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.layerNum=layerNum

    self.layerTab1=nil
    self.layerTab2=nil
    
    self.tbdzzTab1=nil
    self.tbdzzTab2=nil

    self.isStop=false

    self.initTs = nil
    self.canClickTab=true

    spriteController:addPlist("public/acTthq/acTthqImage.plist")
    spriteController:addTexture("public/acTthq/acTthqImage.pvr.ccz")

    return nc
end

function acTbdzzDialog:resetTab()
    local index=0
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
    self.selectedTabIndex = 0
end

function acTbdzzDialog:initTableView()
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end

    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self:tabClick(0)
end

function acTbdzzDialog:tabClick(idx, isEffect)
    if self.selectedTabIndex==0 and self.canClickTab==false then
        do return end
    end

    if isEffect==false then
    else
        PlayEffect(audioCfg.mouseClick)
    end
    local function callBack()
        for k,v in pairs(self.allTabs) do
            if v:getTag()==idx then
                v:setEnabled(false)
                self.selectedTabIndex=idx
                self:getDataByType(idx+1)
            else
                v:setEnabled(true)
            end
        end
    end

    -- 初始化活动数据
    if self.initTs == nil or G_isToday(self.initTs) == false then
        local function realSwitchSubTab(fn,data)
            self.initTs = base.serverTime
            callBack()
        end
        acTbdzzVoApi:requestInitData(realSwitchSubTab)
    else
        callBack()
    end


end

function acTbdzzDialog:hideTabAll()
    if self.layerTab1 then
        self.layerTab1:setPosition(ccp(999333,0))
        self.layerTab1:setVisible(false)
    end
    if self.layerTab2 then
        self.layerTab2:setPosition(ccp(999333,0))
        self.layerTab2:setVisible(false)
    end
end

function acTbdzzDialog:getDataByType(type)
    self:hideTabAll()
    if type==nil then
        type=1
    end
    if self and self.bgLayer then
        self:switchTab(type)
    end
end

function acTbdzzDialog:switchTab(type)
    if type==nil then
        type=1
    end

    if self["tbdzzTab"..type]==nil then
        local tab
        if type==1 then
            tab=acTbdzzTab1:new()
        elseif type==2 then
            tab=acTbdzzTab2:new()
        end
        self["tbdzzTab"..type]=tab
        self["layerTab"..type]=tab:init(self.layerNum,self)
        self.bgLayer:addChild(self["layerTab"..type],10)
    end
    for i=1,2 do
        if(i==type)then
            if(self["layerTab"..i]~=nil)then
                self["layerTab"..i]:setPosition(ccp(0,0))
                self["layerTab"..i]:setVisible(true)
                if self["tbdzzTab"..type].refresh then
                    self["tbdzzTab"..type]:refresh()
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


function acTbdzzDialog:tick()
    if acTbdzzVoApi:acIsStop()==true then
        if self then
            self:close()
            do return end
        end
    end

    if self.isStop~=acTbdzzVoApi:acIsStop() then
        acTbdzzVoApi:setFlag(i,0)
        self.isStop=acTbdzzVoApi:acIsStop()
    end

    for i=1,2 do
        if acTbdzzVoApi:getFlag(i)==0 then
            self:refresh(i)
            acTbdzzVoApi:setFlag(i,1)
        end
    end

end
function acTbdzzDialog:fastTick( )
    if self.tbdzzTab1 then
        self.tbdzzTab1:fastTick()
    end 
end
function acTbdzzDialog:refresh(type)
    if self~=nil then
        if type==nil then
            if self.tbdzzTab1 then
                self.tbdzzTab1:refresh()
            end
            if self.tbdzzTab2 then
                self.tbdzzTab2:refresh()
            end
        else
            if type==1 and self.tbdzzTab1 then
                self.tbdzzTab1:refresh()
            elseif type==2 and self.tbdzzTab2 then
                self.tbdzzTab2:refresh()
            end
        end
    end
end

function acTbdzzDialog:dispose()
    if self.tbdzzTab1 then
        self.tbdzzTab1:dispose()
    end
    if self.tbdzzTab2 then
        self.tbdzzTab2:dispose()
    end

    self.bgLayer=nil
    self.layerNum=nil
    self.layerTab1=nil
    self.layerTab2=nil
    self.tbdzzTab1=nil
    self.tbdzzTab2=nil
    self.canClickTab=nil
    self.initTs = nil
    self.isStop= nil
    self=nil

    spriteController:removePlist("public/acTthq/acTthqImage.plist")
    spriteController:removeTexture("public/acTthq/acTthqImage.pvr.ccz")
end
