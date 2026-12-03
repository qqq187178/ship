-- 军旅兑换 第一个页签
acJldhTab1=commonDialog:new()

function acJldhTab1:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end

function acJldhTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    
    self:initTableView()

    return self.bgLayer
end

function acJldhTab1:initTableView()
    self.cellHeight=145
    self.cfg=acJldhVoApi:getCfg("shopList")
    self.tvNum=SizeOfTable(self.cfg)

    local tvY = 10
    self.tvH = G_SH - 375 - tvY
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd1= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(G_SW, self.tvH),nil)
    self.tv:setPosition(ccp(0, tvY))
    self.tv:setMaxDisToBottomOrTop(50)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
	self.bgLayer:addChild(self.tv,1)

    -- 防止点穿
    G_addScale9Sp(self.bgLayer, ccp(0, tvY+self.tvH), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0,0), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=6})
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function acJldhTab1:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.tvNum
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(G_SW,self.cellHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("bagItemBg2.png",CCRect(285, 100, 10, 5),function()end)
        backSprie:setContentSize(CCSizeMake(G_SW-15, self.cellHeight-10))
        backSprie:setAnchorPoint(ccp(0.5, 0))
        backSprie:setPosition(G_SW/2, 0)
        cell:addChild(backSprie)
        G_addSp(backSprie, ccp(G_getW(backSprie),0), "bagItemBg3.png", {anchorCcp=ccp(1,0)})

        local cellIdx = idx + 1
        local cfg = self.cfg[idx + 1]
        local needProp = FormatItem(cfg.needP,nil,true)[1]
        local targetProp = FormatItem(cfg.getP,nil,true)[1]

        local needPropItem,tmp,needPropNumLb = G_addItem(backSprie, self.layerNum, ccp(30,G_getH(backSprie)/2), 100, needProp, {isShowNum=true,anchorCcp=ccp(0,0.5),childNum=3})
        local arrowSp = G_addSp(backSprie, ccp(G_getPx(needPropItem)+G_getW(needPropItem)+20,G_getPy(needPropItem)), "newUI_arrow2.png", {scale=0.8,noTouch=true, anchorCcp=ccp(0,0.5), childNum=3})
        local targetPropItem = G_addItem(backSprie, self.layerNum, ccp(G_getPx(arrowSp)+G_getW(arrowSp)+20,G_getPy(arrowSp)), 100, targetProp, {isShowNum=true,anchorCcp=ccp(0,0.5),childNum=3})

        local function clickBtnHandler()
            if self.tv and self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                if not G_checkClickEnable() then
                    do return end
                else
                    base.setWaitTime = G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                local function requestCallBack(selectNum)
                    -- 更新军旅宿舍道具数量
                    if needProp.type == "dmt" then
                        dormitoryVoApi:setPropNum(needProp.key,dormitoryVoApi:getPropNum(needProp.key)-needProp.num*selectNum)
                    end
                    self:updateUI()
                end
                acJldhVoApi:showExchangeSD(self.layerNum+1,needProp,targetProp,cellIdx,requestCallBack)
            end
        end
        local btnItem, btnMenu = G_addBtn(backSprie, self.layerNum, ccp(G_getW(backSprie)-100, 43), getlocal("code_gift"), "newUI_btn5.png", "newUI_btn5.png", clickBtnHandler, {touchNum=3, childNum=3,anchorCcp=ccp(0.5, 0.5)})

        local lb = G_addLb(btnItem,ccp(G_getW(btnItem)/2,G_getH(btnItem)+10),getlocal("killRace_shop_buy_permit",{getlocal("ac_redbagback_lb3",{acJldhVoApi:getPropLeftTimes(cellIdx),cfg.limit})}),G_getLS(20, 18),{anchorCcp=ccp(0.5,0)})

        local needPropEnough = false
        local needPropOwnNum = acJldhVoApi:getNeedPropOwnNum(needProp)
        if needPropOwnNum and needPropOwnNum >= needProp.num then
            needPropEnough = true
        end

        if needPropEnough == false then
            needPropNumLb:setColor(G_notOwnedColor)
            btnItem:setEnabled(false)
        end

        if acJldhVoApi:getPropLeftTimes(cellIdx) <= 0 then
            lb:setColor(G_notOwnedColor)
            btnItem:setEnabled(false)
        end

        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then
    elseif fn=="ccTouchEnded"  then
    end
end


function acJldhTab1:updateUI()
    if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == true then
        if self ~= nil and self.tv ~= nil then
            local recordPoint=self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
        end
    end
end

function acJldhTab1:dispose()
    self.layerNum = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end