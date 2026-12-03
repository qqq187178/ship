
acLhljBoxPropNode= {}

function acLhljBoxPropNode:new(layerNum)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.proLbArr = {}
    return nc
end

--设置对话框里的tableView
function acLhljBoxPropNode:init(layerNum,parent)
    local cfg = {u={{gems=300,index=1},{gems=300,index=2}}}
    -- self.propList = shipFormationVoApi:getPropList()
    self.propList = FormatItem(cfg, nil, true)
    self.propList = acLhljBoxVoApi:getPropList()
    local node = CCNode:create()
    node:setContentSize(CCSizeMake(200, 200))
    self.bgLayer = node
    self.layerNum=layerNum
    self.parent=parent
    self:initView()
    self.bgLayer.ctrl = self
    return self.bgLayer
end

function acLhljBoxPropNode:initView()

    local function dialogListener(event,data)
        if G_checkCanRrefreshAfterRequest(self) then
            if data.type == "changeProp" then     
                self:reFreshProLb()
            end
        end
    end
    self.dialogListener=dialogListener
    eventDispatcher:addEventListener("shipFormation.ChangeGem",self.dialogListener)


    local function callBack(...)
        return self:eventHandler1(...)
    end
    local hd1= LuaEventHandler:createHandler(callBack)
    self.tv1=LuaCCTableView:createHorizontalWithEventHandler(hd1,CCSizeMake(G_SW,45),nil)
    self.tv1:setPosition(ccp(0,0))
    self.tv1:setMaxDisToBottomOrTop(80)
    self.tv1:setTableViewTouchPriority(-(self.layerNum-1)*20-7)
    self.bgLayer:addChild(self.tv1,1)
end

function acLhljBoxPropNode:eventHandler1(handler,fn,idx,cel)

    if fn=="numberOfCellsInTableView" then
        return SizeOfTable(self.propList) 
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        tmpSize = CCSizeMake(140,45)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local k = idx + 1
        local cellData = self.propList[k]
        local function addClick(t,t2,tag)
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            if tag == 1 then
                vipVoApi:showRechargeDialog(self.layerNum+1)
            end
        end
        local mw,mh = 70,22.5
        if cellData then
            local ct_f = G_addSp(cell,ccp(mw,mh),"ac_lhlj_prop_f.png",{layerNum = self.layerNum,callFun = addClick,anchorCcp = ccp(0.5,0.5)})
            local ct_cost = G_addItem(cell,self.layerNum,ccp(0,mh),40,cellData,{isNoBg = true,anchorCcp = ccp(0,0.5)})
            local ct_proLb = G_addLb(cell, ccp(mw,mh),FormatNumber(cellData.num),16,{anchorCcp = ccp(0.5,0.5)})
            local tag = k --string.match(cellData.key, "%d+")
            local ct_add = G_addSp(cell,ccp(135,mh),"ac_lhlj_prop_add2.png",{layerNum = self.layerNum,callFun = addClick,anchorCcp = ccp(1,0.5),tag =tonumber(tag)})
            self.proLbArr[idx+1] = ct_proLb
            if k == 2 then
                ct_add:setVisible(false)
            end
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

function acLhljBoxPropNode:reFreshProLb()
    if self.tv1 then
        self.propList = acLhljBoxVoApi:getPropList()
        local recordPoint = self.tv1:getRecordPoint()
        self.tv1:reloadData()
        self.tv1:recoverToRecordPoint(recordPoint)
    end
end

function acLhljBoxPropNode:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    eventDispatcher:removeEventListener("shipFormation.ChangeGem",self.dialogListener)
end




