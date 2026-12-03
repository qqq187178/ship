acSilentHunterDialog=commonDialog:new()
function acSilentHunterDialog:new( layerNum )
    local nc = {}
    setmetatable(nc,self)
    self.__index =self
    self.acTab1=nil
    self.acTab2=nil

    self.layerTab1=nil
    self.layerTab2=nil
    self.layerNum=layerNum
    G_addFlickerPlist()

    return nc
end

function acSilentHunterDialog:doUserHandler()
    self:showActivityBg(175)
end

function acSilentHunterDialog:resetTab( )
    -- resetTab 这个方法最先执行，跨天刷数据，防止首次打开板子，创建后再刷新
    -- local vo=acSilentHunterVoApi:getAcVo()
    -- if not G_isToday(vo.lastTime) then
    --     acSilentHunterVoApi:refreshClear()
    -- end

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
    self:tabClick(0,false)
end

function acSilentHunterDialog:initTableView()
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    local function callBack(...)
    end
    local hd=LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-10,self.bgLayer:getContentSize().height-85-120),nil)
    self.tv:setPosition(ccp(30,165))
end

function acSilentHunterDialog:tabClick(idx,isEffect)
    if(isEffect)then
        PlayEffect(audioCfg.mouseClick)
    end
    local function showHandler()
        for k,v in pairs(self.allTabs) do
            if v:getTag()==idx then
                v:setEnabled(false)
                self.selectedTabIndex=idx
            else
                v:setEnabled(true)
            end
        end
        self:getDataByType(idx + 1)
    end
    if idx==1 then
        local function callBack(fn,data)
              local ret,sData = base:checkServerData(data)
              if ret==true then
                  if sData and sData.data then
                      if sData.data.silentHunter then
                        acSilentHunterVoApi:updateSpecialData(sData.data.silentHunter)
                      end
                      showHandler()
                  end
              end
        end
        socketHelper:acSilentHunterReq_taskInfo(callBack)
    else
        showHandler()
    end
end
function acSilentHunterDialog:getDataByType(type)
    if(type==nil)then
      type=1
    end 
    if type==1 then
        if self.layerTab1 ==nil then
            self.acTab1=acSilentHunterTab1:new(self.layerNum)
            self.layerTab1=self.acTab1:init()
            self.bgLayer:addChild(self.layerTab1,1);
        else
            self.acTab1:update()
        end
        self.layerTab1:setVisible(true)
        self.layerTab1:setPosition(ccp(0,0))
        
        if self.layerTab2 then
            self.layerTab2:setVisible(false)
            self.layerTab2:setPosition(ccp(99930,0))
        end
    elseif type==2 then

        if self.layerTab2 ==nil then
            self.acTab2=acSilentHunterTab2:new(self.layerNum)
            self.layerTab2=self.acTab2:init()
            self.bgLayer:addChild(self.layerTab2,1);
        end
        self.layerTab2:setVisible(true)
        self.layerTab2:setPosition(ccp(0,0))
        self.acTab2:refresh()

        if self.layerTab1 then
            self.layerTab1:setVisible(false)
            self.layerTab1:setPosition(ccp(10000,0))
        end 
    end
end



function acSilentHunterDialog:initTableView()
end

function acSilentHunterDialog:tick()
    local vo=acSilentHunterVoApi:getAcVo()

    if activityVoApi:isStart(vo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
        if self then
            self:close()
            do return end
        end
    end

    -- if not G_isToday(vo.lastTime) then
    --     acSilentHunterVoApi:refreshClear()
    -- end
    -- self:setIconTipVisibleByIdx(acSilentHunterVoApi:checkTab2Tip(),2)
    -- self:setIconTipVisibleByIdx(acSilentHunterVoApi:checkTab3Tip(),3)
end

function acSilentHunterDialog:update()
    if self.acTab1 then
        self.acTab1:update()
    end
end

function acSilentHunterDialog:dispose()
    G_removeFlickerPlist()
    if self.layerTab1 then
        self.acTab1:dispose()
    end
    if self.layerTab2 then
        self.acTab2:dispose()
    end
    self.acTab1=nil
    self.acTab2=nil
    self.layerTab1=nil
    self.layerTab2=nil
end