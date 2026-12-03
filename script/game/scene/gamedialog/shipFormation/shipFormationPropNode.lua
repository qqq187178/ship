
shipFormationPropNode= {}

function shipFormationPropNode:new(layerNum)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.proLbArr = {}
    return nc
end

--设置对话框里的tableView
function shipFormationPropNode:init(layerNum,parent)
    local node = CCNode:create()
    node:setContentSize(CCSizeMake(200, 200))
    self.bgLayer = node
    self.layerNum=layerNum
    self.parent=parent
    local cfg = {u={{gems=300,index=1},{gems=300,index=2},{gems=300,index=3},{gems=300,index=4}}}
    self.propList = shipFormationVoApi:getPropList()
    self:initView()
    self.bgLayer.ctrl = self
    return self.bgLayer
end

function shipFormationPropNode:initView()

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

function shipFormationPropNode:eventHandler1(handler,fn,idx,cel)

    if fn=="numberOfCellsInTableView" then
        return SizeOfTable(self.propList) 
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        tmpSize = CCSizeMake(140,45)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local cellData = self.propList[idx+1].value
        local isAdd = self.propList[idx+1].isAdd
        local function addClick(t,t2,tag)
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            local type 
            if tag == 1 or tag == 2 then        --部署会议
                type = 1
            elseif tag == 3  or tag == 4 then    --宝石挖掘
                type = 2
            end
            local callback2 = function (type)
                if type == 1 then
                    shipFormationVoApi:showFMProduceDialog(self.layerNum)
                elseif type == 2 then
                    crazytankMineVoApi:main(self.layerNum + 1)
                end
                self.parent:close()
            end
            require "luascript/script/game/scene/gamedialog/heroDialog/heroEquipSmallDialog"
            smallDialog:showHeroEquipPropJumpDialog(cellData,cellData.num,type,{1},100,self.layerNum+1,callback2)
        end
        if cellData then
            local ct_cost = G_addItem(cell,self.layerNum,ccp(0,20),40,cellData,{isNoBg = true,anchorCcp = ccp(0,0.5)})
            local ct_proLb = G_addLb(cell, ccp(70,20),FormatNumber(cellData.num),16,{anchorCcp = ccp(0.5,0.5)})
            -- if isAdd then
                local tag = string.match(cellData.key, "%d+")
                local ct_add = G_addSp(cell,ccp(135,20),"newUI_plusBtn.png",{layerNum = self.layerNum,callFun = addClick,anchorCcp = ccp(1,0.5),tag =tonumber(tag)})
            -- end
            self.proLbArr[idx+1] = ct_proLb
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

function shipFormationPropNode:reFreshProLb()
    for k,v in pairs(self.proLbArr) do  
        v:setString(FormatNumber(shipFormationVoApi:getPropNum(self.propList[k].value.key)))
    end
end

function shipFormationPropNode:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    eventDispatcher:removeEventListener("shipFormation.ChangeGem",self.dialogListener)
end




