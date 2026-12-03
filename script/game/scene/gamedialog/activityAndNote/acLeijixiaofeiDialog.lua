acLeijixiaofeiDialog = commonDialog:new()

function acLeijixiaofeiDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.acTab1=nil
    self.acTab2=nil
    self.layerTab1=nil
    self.layerTab2=nil

    self.isStop=false
    self.isToday=true

    G_ap("public/acSuperEquipEvent", 1)

    return nc
end

function acLeijixiaofeiDialog:doUserHandler()
    self:showActivityBg(175)
end

function acLeijixiaofeiDialog:resetTab()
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

function acLeijixiaofeiDialog:initTableView()


    local function callback( ... )
    end

    local hd= LuaEventHandler:createHandler(callback)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-10,400),nil)
  
    self:tabClick(0,false)
end

function acLeijixiaofeiDialog:tabClick(idx,isEffect)
    if(isEffect)then
        PlayEffect(audioCfg.mouseClick)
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
            self.acTab1=acLeijixiaofeiTab1:new()
            self.layerTab1=self.acTab1:init(self.layerNum)
            self.bgLayer:addChild(self.layerTab1)
        end
        if self.layerTab1 then
            self.layerTab1:setPosition(ccp(0,0))
            self.layerTab1:setVisible(true)
            self:refresh(1)
        end
        if self.layerTab2 then
            self.layerTab2:setPosition(ccp(999333,0))
            self.layerTab2:setVisible(false)
        end
    elseif(idx==1)then
        if(self.acTab2==nil)then
            self.acTab2=acLeijixiaofeiTab2:new()
            self.layerTab2=self.acTab2:init(self.layerNum)
            self.bgLayer:addChild(self.layerTab2)
        end
        if self.layerTab1 then
            self.layerTab1:setPosition(ccp(999333,0))
            self.layerTab1:setVisible(false)
        end
        if self.layerTab2 then            
            local function getRanklist(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    if sData.data and sData.data.ranklist then
                        acLeijixiaofeiVoApi:setRanklist(sData.data.ranklist)
                        acLeijixiaofeiVoApi:setRank(sData.data.rank)
                    end
                    self.layerTab2:setPosition(ccp(0,0))
                    self.layerTab2:setVisible(true)
                    self:refresh(2)
                end
                
            end
            socketHelper:leijixiaofei(1,nil,nil,getRanklist)
        end
    end
end

function acLeijixiaofeiDialog:update()
    if self.acTab1 and self.acTab1.refresh then
        self.acTab1:refresh()
    end
end

function acLeijixiaofeiDialog:tick()
    local vo=acLeijixiaofeiVoApi:getAcVo()
    if activityVoApi:isStart(vo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
        if self then
            self:close()
            do return end
        end
    end

    local isSearchToday=acLeijixiaofeiVoApi:isSearchToday()
    local acIsStop=acLeijixiaofeiVoApi:acIsStop()

    if self.isStop~=acIsStop or self.isToday~=isSearchToday then
        self:refresh(1)
        self:refresh(2)
        self.isStop=acIsStop
        self.isToday=isSearchToday
    end
    
end
function acLeijixiaofeiDialog:refresh( tab )
    if tab ==1 then
        if self.acTab1 and self.acTab1.refresh then
            self.acTab1:refresh()
        end
    end
     if tab ==2 then
        if self.acTab2 and self.acTab2.refresh then
            self.acTab2:refresh()
        end
    end
end
function acLeijixiaofeiDialog:dispose()
    if self.acTab1 and self.acTab1.dispose then
        self.acTab1:dispose()
    end
    if self.acTab2 and self.acTab1.dispose then
        self.acTab2:dispose()
    end
    self.acTab1=nil
    self.acTab2=nil
    self.layerTab1=nil
    self.layerTab2=nil
    self.isStop=nil
    self.isToday=nil
    
    G_rp("public/acSuperEquipEvent", 1)
end

