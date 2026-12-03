shipFormationBagDialog=commonDialog:new()
function shipFormationBagDialog:new() 
    local nc={
        layerTab1=nil, 
        layerTab2=nil, 

        acTab1=nil,
        acTab2=nil,
        btnLayerNum=100,
        selectedTabIndex = 1
    }
    setmetatable(nc,self)
    self.__index=self
    return nc
end

function shipFormationBagDialog:dispose()
    self.layerNum = nil
    G_rj("public/shipFormation/ship_fm_f_s.png")
    
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end

function shipFormationBagDialog:resetTab()
    local index=0
    local xTb = {G_SW/2-210, G_SW/2, G_SW/2+210}
    for k,v in pairs(self.allTabs) do
        local  tabBtnItem=v
        local sc=1.05
        local tabY = self.bgSize.height-tabBtnItem:getContentSize().height/2-80
        tabBtnItem:setScale(sc)
        tabBtnItem:setPosition(xTb[k], tabY)
        if index==self.selectedTabIndex then
            tabBtnItem:setEnabled(false)
        end
        index=index+1
    end
    self.selectedTabIndex = 1
end


function shipFormationBagDialog:initTableView()

    self.bagData = shipFormationVoApi:getBagData(self.selectedTabIndex)
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW,G_SH - 212),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(ccp(0,0))
    self.bgLayer:addChild(self.tv)

    if self.specialTabBtn then
        self.specialTabBtn:setTouchPriority(-(self.layerNum-1)*20-7)
    end
    if self.closeBtn then
        self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-7)
    end

    local nf = G_addSp(self.bgLayer,ccp(104,G_SH - 180),"ship_fm_num_f.png",{anchorCcp = ccp(0.5,0.5)})
    local proNum = G_addLb(nf,getCenterPoint(nf),"48/200",G_getLS(20,18),{fColor= ccc3(255,230,175),anchorCcp = ccp(0.5,0.5)})
    self.proNum = proNum
    self.proNumNode = nf

    self.panelLineBg:setOpacity(0)
    self:tabClick(0)

    local function dialogListener(event,data)
        if G_checkCanRrefreshAfterRequest(self) then
            if data.type == "resolve" then     --转移
                self:getDataByIdx(self.selectedTabIndex)
            elseif data.type == "xiangqian" then
                self:close()
            end
        end
    end
    self.dialogListener=dialogListener
    eventDispatcher:addEventListener("shipFormation.ChangeGem",self.dialogListener)

    G_addSp_noPlist(self.bgLayer, "public/shipFormation/ship_fm_f_s.png", ccp(G_SW/ 2,0), {anchorCcp=ccp(0.5,0), childNum=0})
end

function shipFormationBagDialog:tabClick(idx,isEffect)
    if isEffect==false then
    else
        PlayEffect(audioCfg.mouseClick)
    end
    local function callBack()
        for k,v in pairs(self.allTabs) do
            if v:getTag()==idx then
                self.selectedTabIndex=idx + 1
                v:setEnabled(false)
                self:getDataByIdx(idx+1)
            else
                v:setEnabled(true)
            end
        end
    end

    callBack()
end

function shipFormationBagDialog:getDataByIdx(tabType)
    if tabType==nil then
        tabType=1
    end
    self.bagData = shipFormationVoApi:getBagData(self.selectedTabIndex)
    if self.tv then
        self.tv:reloadData()
    end

    local cur,max = shipFormationVoApi:getCurAndMaxGemNum()
    self.proNum:setString(cur .. "/" .. max)
    self.proNumNode:setVisible(self.selectedTabIndex == 2)
    self.tv:setPositionY(self.selectedTabIndex == 2 and 0 or 36)
end

function shipFormationBagDialog:eventHandler(handler,fn,idx,cel)
    local width = G_SW
    local height = 114
    local size = CCSizeMake(width,height)
    if fn=="numberOfCellsInTableView" then
        if(next(self.bagData)==nil)then
            return 0
        end
        return #self.bagData
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize=size
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local function cellClick()
            -- body
        end
        local cellNode
        local itemW1 = 100
        local midW1 = 26
        local sx = 19
        local cellData = self.bagData[idx + 1]
        local  callback = function() 
            if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==true then
                return false
            else
                return true
            end
        end
        if cellData then
            local posXTb = G_getIconSequencePosx(1,itemW1 + midW1,sx + itemW1 / 2,SizeOfTable(cellData))
            for key, value in pairs(cellData) do
                if self.selectedTabIndex == 1 then
                    local item1 = G_addItem(cell,self.layerNum,ccp(posXTb[key],height / 2),100,value,{isShowNum = true,anchorCcp = ccp(0.5,0.5)})
                elseif self.selectedTabIndex == 2 then
                    local rItem = shipFormationVoApi:createGemIcon(value,cell,ccp(posXTb[key],height / 2),{callback = callback,layerNum = self.layerNum})
                elseif self.selectedTabIndex == 3 then
                    local rItem = shipFormationVoApi:createGemDebrisIcon(value,cell,ccp(posXTb[key],height / 2),{callback = callback,layerNum = self.layerNum})
                end
            end
        end
        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then

    elseif fn=="ccTouchEnded"  then
       
    end
end

function shipFormationBagDialog:tick()
   
end

function shipFormationBagDialog:updateCell()
   
end

function shipFormationBagDialog:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    eventDispatcher:removeEventListener("shipFormation.ChangeGem",self.dialogListener)

end




