acEquipSearchDialogIIForKo=commonDialog:new()

function acEquipSearchDialogIIForKo:new(layerNum)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.layerNum=layerNum

    self.layerTab1=nil
    self.layerTab2=nil
    self.layerTab3=nil
    
    self.equipSearchIITab1=nil
    self.equipSearchIITab2=nil
    self.equipSearchIITab3=nil

    self.isStop=false
    self.isToday=true

    return nc
end

--设置或修改每个Tab页签
function acEquipSearchDialogIIForKo:resetTab()
    local index=0
    for k,v in pairs(self.allTabs) do
         local  tabBtnItem=v

        if index==0 then
            tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+20,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
        elseif index==1 then
            tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+24+tabBtnItem:getContentSize().width,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
        elseif index==2 then
            tabBtnItem:setPosition(521,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
        end

        if index==self.selectedTabIndex then
            tabBtnItem:setEnabled(false)
        end
        index=index+1
    end
    self.selectedTabIndex = 0
end


function acEquipSearchDialogIIForKo:hideTabAll()
    if self.layerTab1 then
        if self.equipSearchIITab1 and self.equipSearchIITab1.noAction == nil then
            self.equipSearchIITab1:stopTotalActions()
        end
        self.layerTab1:setPosition(ccp(999333,0))
        self.layerTab1:setVisible(false)
    end
    if self.layerTab2 then
        self.layerTab2:setPosition(ccp(999333,0))
        self.layerTab2:setVisible(false)
    end
    if self.layerTab3 then
        self.layerTab3:setPosition(ccp(999333,0))
        self.layerTab3:setVisible(false)
    end
end

function acEquipSearchDialogIIForKo:getDataByType(type)
    local function equipsearchListCallback(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if self and self.bgLayer then
                local rankList
                if sData.data and sData.data.equipSearchII and sData.data.equipSearchII.rankList then
                    rankList=sData.data.equipSearchII
                    acEquipSearchIIVoApi:updateData(rankList)
                    self:switchTab(type)
                    self:refresh(type)

                    -- acEquipSearchIIVoApi:setLastListTime(base.serverTime)
                    acEquipSearchIIVoApi:setFlag(2,1)
                end
            end
        end
    end
    -- if type==2 and flag==-1 then
    if type==2 and acEquipSearchIIVoApi:getFlag(2)==-1 then
        acEquipSearchIIVoApi:clearRankList()
        self:hideTabAll()
        socketHelper:activeEquipsearchII(2,equipsearchListCallback)
    else
        if self and self.bgLayer then
            self:switchTab(type)
        end
    end

end

-- function acEquipSearchDialogIIForKo:tabClickColor(idx)
-- end

--点击tab页签 idx:索引
function acEquipSearchDialogIIForKo:tabClick(idx)
    for k,v in pairs(self.allTabs) do
        if v:getTag()==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
            local tabBtnItem = v
            local tabBtnLabel=tolua.cast(tabBtnItem:getChildByTag(31),"CCLabelTTF")
            tabBtnLabel:setColor(G_ColorWhite)
            self:getDataByType(idx+1)
        else
            v:setEnabled(true)
            local tabBtnItem = v
            local tabBtnLabel=tolua.cast(tabBtnItem:getChildByTag(31),"CCLabelTTF")
            tabBtnLabel:setColor(G_TabLBColorGreen)
        end
    end
end

function acEquipSearchDialogIIForKo:switchTab(type)
    if type==nil then
        type=1
    end
    if type==1 then
        if self.equipSearchIITab1==nil then
            -- local obj = acEquipSearchIITab1ForKo:new(self)
            self.equipSearchIITab1=acEquipSearchIITab1ForKo:new(self)
            self.layerTab1=self.equipSearchIITab1:init(self.layerNum,0,self)
            self.bgLayer:addChild(self.layerTab1)
        end
        if self.layerTab1 then
            if self.equipSearchIITab1 and self.equipSearchIITab1.noAction == true then
                self.equipSearchIITab1:startTotalActions()
                print("self.equipSearchIITab1.noAction")
            end
            self.layerTab1:setPosition(ccp(0,0))
            self.layerTab1:setVisible(true)
        end
        if self.layerTab2 then
            self.layerTab2:setPosition(ccp(999333,0))
            self.layerTab2:setVisible(false)
        end
        if self.layerTab3 then
            self.layerTab3:setPosition(ccp(999333,0))
            self.layerTab3:setVisible(false)
        end
    elseif type==2 then
        if self.equipSearchIITab2==nil then
            self.equipSearchIITab2=acEquipSearchIITab2:new(self)
            self.layerTab2=self.equipSearchIITab2:init(self.layerNum,1,self)
            self.bgLayer:addChild(self.layerTab2)
        end
        if self.layerTab1 then
            if self.equipSearchIITab1 and self.equipSearchIITab1.noAction == nil then
                self.equipSearchIITab1:stopTotalActions()
            end
            self.layerTab1:setPosition(ccp(999333,0))
            self.layerTab1:setVisible(false)
        end
        if self.layerTab2 then
            self.layerTab2:setPosition(ccp(0,0))
            self.layerTab2:setVisible(true)
        end
        if self.layerTab3 then
            self.layerTab3:setPosition(ccp(999333,0))
            self.layerTab3:setVisible(false)
        end
    elseif type==3 then
        if self.equipSearchIITab3==nil then
            self.equipSearchIITab3=acEquipSearchIITab3ForKo:new(self)
            self.layerTab3=self.equipSearchIITab3:init(self.layerNum,1,self)
            self.bgLayer:addChild(self.layerTab3)
        end
        if self.layerTab1 then
            if self.equipSearchIITab1 and self.equipSearchIITab1.noAction == nil then
                self.equipSearchIITab1:stopTotalActions()
            end
            self.layerTab1:setPosition(ccp(999333,0))
            self.layerTab1:setVisible(false)
        end
        if self.layerTab2 then
            self.layerTab2:setPosition(ccp(999333,0))
            self.layerTab2:setVisible(false)
        end
        if self.layerTab3 then
            self.layerTab3:setPosition(ccp(0,0))
            self.layerTab3:setVisible(true)
        end
    end
end


function acEquipSearchDialogIIForKo:tick()
    local vo=acEquipSearchIIVoApi:getAcVo()
    if activityVoApi:isStart(vo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
        if self then
            self:close()
            do return end
        end
    end

    local isSearchToday=acEquipSearchIIVoApi:isSearchToday()
    local acIsStop=acEquipSearchIIVoApi:acIsStop()

    if self.isStop~=acIsStop or self.isToday~=isSearchToday then
        self:refresh()
        self.isStop=acIsStop
        self.isToday=isSearchToday
    end

end

function acEquipSearchDialogIIForKo:refresh(type)
    if self~=nil then
        if type==nil then
            if self.equipSearchIITab1 then
                self.equipSearchIITab1:refresh()
            end
            if self.equipSearchIITab2 then
                self.equipSearchIITab2:refresh()
            end
        else
            if type==1 and self.equipSearchIITab1 then
                self.equipSearchIITab1:refresh()
            elseif type==2 and self.equipSearchIITab2 then
                self.equipSearchIITab2:refresh()
            end
        end
    end
end

function acEquipSearchDialogIIForKo:dispose()
    if self.equipSearchIITab1 then
        self.equipSearchIITab1:dispose()
    end
    if self.equipSearchIITab2 then
        self.equipSearchIITab2:dispose()
    end
    if self.equipSearchIITab3 then
        self.equipSearchIITab3:dispose()
    end

    self.bgLayer=nil
    self.layerNum=nil
    self.layerTab1=nil
    self.layerTab2=nil
    self.layerTab3=nil

    self.equipSearchIITab1=nil
    self.equipSearchIITab2=nil
    self.equipSearchIITab3=nil

    self.isStop=nil
    self.isToday=nil
    self=nil
end