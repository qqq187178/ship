acYjqxTab3={}

function acYjqxTab3:new()
    local nc = {}
    setmetatable(nc, self)
	self.__index=self
    nc.proItem = {}
	return nc
end	

function acYjqxTab3:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    
    self:initView()
    self:initTableView()
    return self.bgLayer
end

function acYjqxTab3:initView()

    local topForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end)
    topForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    topForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
    topForbidSp:setAnchorPoint(ccp(0.5, 0))
    topForbidSp:setPosition(G_VisibleSizeWidth/2,G_SH - 245)
    topForbidSp:setVisible(false)
    self.bgLayer:addChild(topForbidSp)

    self.vo= acYjqxVoApi:getAcVo()
    local item = FormatItem(self.vo.acCfg.activeProp,nil,true)[2] 
    local tfloor = G_addSp(self.bgLayer, ccp(G_SW / 2,G_SH -233), "ac_yjqx_num_f.png", {childNum = 1,anchorCcp=ccp(0.5,0.5)})
    local icon = G_addSp(tfloor, ccp(G_getW(tfloor) / 2 -10 ,G_getH(tfloor) / 2), item.pic, {scale = 0.4,childNum = 1,anchorCcp=ccp(0.5,0.5)})
    self.proNum = G_addLb(tfloor, ccp(G_getW(tfloor) / 2 + 10,G_getH(tfloor) / 2),"", G_getLS(18,16), {anchorCcp=ccp(0,0.5), childNum=1})
end

function acYjqxTab3:updateUI()
    local item = FormatItem(self.vo.acCfg.activeProp,nil,true)[2] 
    local num = acYjqxVoApi:getYjqxProNum(item.key)
    self.proNum:setString(num)
end

function acYjqxTab3:initTableView()
    self.taskLayer=CCLayer:create()
    self.taskLayer:setContentSize(CCSizeMake(G_SW,G_SH))
    self.taskLayer:setPosition(0,0)
    self.bgLayer:addChild(self.taskLayer)

    self.shopData = acYjqxVoApi:getShopSortData()

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW,G_SH - 250),nil)
    -- self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setPosition(ccp(0,0))
    self.taskLayer:addChild(self.tv)
end


function acYjqxTab3:eventHandler(handler,fn,idx,cel)
    local width = G_SW
    local height = 182
    local size = CCSizeMake(width,height)
    if fn=="numberOfCellsInTableView" then
        if(next(self.shopData)==nil)then
            return 0
        end
        return #self.shopData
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
        local itemW1 = 148
        local midW1 = 35
        local sx = 70
        local cellData = self.shopData[idx + 1]
        if cellData then
            local posXTb = G_getIconSequencePosx(1,itemW1 + midW1,sx + itemW1 / 2,SizeOfTable(cellData))
            for key, value in pairs(cellData) do
                local itemBg = G_addSp(cell, ccp(posXTb[key],height / 2), "supplyShop_itemBg.png", {anchorCcp=ccp(0.5, 0.5)})
                local bW,bH = G_getW(itemBg),G_getH(itemBg)
                --奖励
                local rd = FormatItem(value.r, nil, true)
                local cost = FormatItem(value.cost, nil, true)[1]
                local icon = G_addItem(itemBg,self.layerNum,ccp(bW / 2, bH - 30),80,rd[1],{isShowNum = true,anchorCcp = ccp(0.5,1)})
                -- icon:setAnchorPoint(ccp(0.5, 1))
                -- icon:setPosition(ccp(bW / 2, bH - 30))
                -- itemBg:addChild(icon)

                if rd[1] and rd[1].type == "p" then
                    G_showPropDetail2(rd[1].key,icon,nil,nil,self.layerNum,88,0)
                end

                -- 已经购买的次数
                local getLb = G_addLb(itemBg, ccp(bW / 2, 55),"", G_getLS(18,16), {anchorCcp=ccp(0.5, 0.5), childNum=2})
               
                --购买按钮
                local function buyFunc(idx)
                    self:buyItem(idx)
                end
                local buyItem, buyMenu = G_addBtn(itemBg, self.layerNum, ccp(bW / 2, 0), "", "supplyShop_btn_itemBuy.png", "supplyShop_btn_itemBuy.png", buyFunc, {tag = value.sortIndex,touchNum=2, anchorCcp=ccp(0.5, 0), childNum=1})
                
                local priceLb = G_addLb(buyItem, ccp(bW / 2 + 15, G_getH(buyItem) / 2),"", G_getLS(18,16), {anchorCcp=ccp(0.5, 0.5), childNum=1})
                
                local itemIcon = G_addSp(buyItem, ccp(bW / 2 - 15, G_getH(buyItem) / 2), cost.pic, {anchorCcp=ccp(0.5, 0.5),scale = 0.4})
                
                cellNode = {itemIcon = itemIcon,getLb = getLb,priceLb = priceLb,buyItem = buyItem,idx = value.index}
                
                self:updateCell(cellNode,value.index)
            end
        end
        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then

    elseif fn=="ccTouchEnded"  then
       
    end
end

function acYjqxTab3:updateCell(cell,idx)
    local getNum = self.vo.shop[idx]
    local cellCfg = self.vo.acCfg.shopList[idx]
    if cellCfg.buyLimit then
        cell.getLb:setVisible(true)
        local str = cellCfg.buyLimit - getNum
        cell.getLb:setString(str .. "/" .. cellCfg.buyLimit)
        if str <= 0 then
            cell.priceLb:setPositionX(74)
            cell.priceLb:setString(getlocal("ac_yjqx_box_shop_tips"))
            cell.getLb:setColor(G_ColorRed)
            cell.buyItem:setEnabled(false)
            cell.itemIcon:setVisible(false)
        else
            cell.priceLb:setPositionX(89)
            cell.getLb:setColor(G_ColorWhite)
            cell.itemIcon:setVisible(true)
            cell.buyItem:setEnabled(true)
            cell.priceLb:setString(FormatItem(cellCfg.cost,nil,true)[1].num)
        end
    else
        cell.itemIcon:setVisible(true)
        cell.buyItem:setEnabled(true)
        cell.getLb:setVisible(false)
        cell.priceLb:setString(FormatItem(cellCfg.cost,nil,true)[1].num)
    end
end 

function acYjqxTab3:buyItem(idx)
    local state = acYjqxVoApi:checkShopListState(idx)
    if state == 2 then  
    elseif state == 1 then 
        local cfg = self.vo.acCfg.shopList[idx]
        local costCfg = FormatItem(cfg.cost,nil,true)[1]  
        local rd = FormatItem(cfg.r, nil, true)[1]
        local maxNum
        local proNum = acYjqxVoApi:getYjqxProNum(costCfg.key)
        local canNum = math.floor(proNum / costCfg.num)
        if cfg.buyLimit then
            maxNum = cfg.buyLimit - self.vo.shop[idx]  
        else
            maxNum = canNum
        end
        maxNum = maxNum > canNum and canNum or maxNum
        if maxNum <= 0 then
            G_showTipsDialog(getlocal("noenough_prop1"))
            return 
        end
        local function confirmFunc(selectNum)
            local function callback(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.yjqx then
                    if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"})== true then
                        acYjqxVoApi:updateData(sData.data.yjqx)
                        FormatItem2(sData.data.yjqx.reward, true, true)
                        self.shopData = acYjqxVoApi:getShopSortData()
                        self.tv:reloadData()
                        self:updateUI()
                        -- self.parent:refreshRedPoint()
                    end
                end
            end
            socketHelper:yjqx_shop(idx,selectNum,callback)
        end
        local params = {} -- newSmall的基础参数
        params.layerNum = self.layerNum + 1
        params.titleStr = " "
        params.width = 540
        params.height = 500
        params.jpgBg = true

        params.dataTb = {} -- newSmall的特殊处理参数
        params.dataTb.selectCallBack = confirmFunc
        params.dataTb.item = rd
        params.dataTb.btn = { pic = "newUI_btn5.png", str = getlocal("buy")}
        params.dataTb.selectMax = maxNum
        params.dataTb.selectMin = params.dataTb.selectMax > 0 and 1 or params.dataTb.selectMax
        params.dataTb.costItem = { pic = costCfg.pic, num = costCfg.num, scale = 0.35}
        G_showSelectNumNewSD(params)
    end
end

function acYjqxTab3:dispose()
    self.proItem = {}
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
