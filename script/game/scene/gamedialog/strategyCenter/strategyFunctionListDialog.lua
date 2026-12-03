-- 新版战略中心界面（功能入口的汇总）
strategyFunctionListDialog=commonDialog:new()

function strategyFunctionListDialog:new(layerNum)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    
    G_ap("public/strategyCenter/strategyCenter_join")
    return nc
end

--设置或修改每个Tab页签
function strategyFunctionListDialog:initFunctionTb()

    local tipFontSize = 25

    self.functionTb = {}
    -- 战略中心
    local function callFunc1()
        strategyCenterVoApi:showStrategyCenterDialog(self.layerNum+1)
    end
    local alienWeaponTb={nameKey="strategyCenter_text",callBack=callFunc1,index=1}
    table.insert(self.functionTb,alienWeaponTb)

    -- 间谍系统
    if spyVoApi:getSwitch() == true then
        local function callFunc2()
            spyVoApi:showMainDialog(self.layerNum+1)
        end
        local spyTb={nameKey="spy_title",callBack=callFunc2,index=2}
        table.insert(self.functionTb, spyTb)
    end
    -- 按钮排序
    local function sortAsc(a, b)
        if a and b and a.index and b.index and tonumber(a.index) and tonumber(b.index) then
            return a.index < b.index
        end
    end
    table.sort(self.functionTb,sortAsc)
end

--设置对话框里的tableView
function strategyFunctionListDialog:initTableView()
    self.panelLineBg:setVisible(false)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)

    G_addSp_noPlist(self.bgLayer, "public/tactical/zjkz_join_bkg1.jpg", ccp(0,G_SH-80), {anchorCcp=ccp(0,1), childNum=0})
    G_addSp_noPlist(self.bgLayer, "public/tactical/zjkz_join_bkg2.jpg", ccp(0,0), {anchorCcp=ccp(0,0), childNum=0})

    self:initFunctionTb()
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW, G_SH-100),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(0,0)
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv,2)
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function strategyFunctionListDialog:eventHandler(handler,fn,idx,cel)
    local oneH = 250
    local cellH = #self.functionTb * oneH
    if fn=="numberOfCellsInTableView" then
        return 1
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        tmpSize=CCSizeMake(G_SW, cellH) 
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local sy = cellH - 30
        for k,v in pairs(self.functionTb) do
            local sx = G_SW/2
            local function onSelectAll()
                -- 0604添加tv拖动判断
                if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                    if G_checkClickEnable()==false then
                        do
                            return
                        end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)
                    v.callBack()
                end
            end
            
            local buildSp=G_addSp(cell, ccp(sx,sy) , "strategy_join"..k..".png", {anchorCcp=ccp(0.5, 1), layerNum=self.layerNum, touchNum=2, callFun=onSelectAll})
            local bw = G_getW(buildSp)
            local bh = G_getH(buildSp)
            G_addLb(buildSp, ccp(bw/2, 45), getlocal(v.nameKey), G_getLS(20,18), {anchorCcp=ccp(0.5, 0.5)})

            sy = sy - oneH
        end
        return cell
   elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
   elseif fn=="ccTouchMoved" then
        self.isMoved=true
   elseif fn=="ccTouchEnded"  then
       
   end
end

--点击tab页签 idx:索引
function strategyFunctionListDialog:tabClick(idx)
        PlayEffect(audioCfg.mouseClick)
        
        for k,v in pairs(self.allTabs) do
         if v:getTag()==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
            self:tabClickColor(idx)
            self:doUserHandler()
            self:getDataByType(idx)
            
         else
            v:setEnabled(true)
         end
    end

    self:resetForbidLayer()
end

--用户处理特殊需求,没有可以不写此方法
function strategyFunctionListDialog:doUserHandler()

end

--点击了cell或cell上某个按钮
function strategyFunctionListDialog:cellClick(idx)

end

function strategyFunctionListDialog:tick()
    if G_isNull(self.tipSp) == false then
        if tradeWarVoApi:checkOpen() == true and tradeWarVoApi:getPersonTradeCanRewardNum() > 0 then
            self.tipSp:setVisible(true)
        else
            self.tipSp:setVisible(false)
        end
    end
end

function strategyFunctionListDialog:isShowLayer()
    if self and self.bgLayer then
        return self.bgLayer:isVisible()
    end
    return false
end

function strategyFunctionListDialog:dispose()
    self.tipSp=nil
    self.expandIdx=nil
    self.leftBtn=nil
    self.layerNum=nil
    self.showAlienWeaponFuncList = nil
    self=nil
    
    G_rp("public/tactical/zjtz_join")
end
