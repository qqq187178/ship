acQdjmProgSD=newSmallDialog:new()

function acQdjmProgSD:new()
	local nc = {
    }
    setmetatable(nc, self)
    self.cjList = {{},{},{},{},{}}
    self.dialogHeight = 720
    self.dialogWidth = 540

	self.__index=self
	return nc
end

function acQdjmProgSD:initContent()
	local vo = acQdjmVoApi:getAcVo()
    local cfg = acQdjmVoApi:getAcCfg()

    self.addTableViewForbidSp = true -- 增加屏蔽层
    self.tvForbidCfg = { {self.dialogHeight - 50, 5}, 8}
    
    self:refreshcjList()
    self:initTab2Layer()

end

function acQdjmProgSD:refreshcjList()
    local vo = acQdjmVoApi:getAcVo()
    local cfg = acQdjmVoApi:getAcCfg()
    local oList = G_clone(cfg.progList)
    local tempTb = {}
    self.cjList = {}
    for k, v in pairs(oList) do
        oList[k].index = k
        if vo.prd and vo.prd["i"..k] == 1 then
            table.insert(tempTb,oList[k])
        else
            table.insert(self.cjList,oList[k])
        end
    end
    for k, v in pairs(tempTb) do
        table.insert(self.cjList,tempTb[k])
    end

end

function acQdjmProgSD:initTab2Layer()
    local function callBack2(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            if(next(self.cjList)==nil)then
                return 0
            end
            return SizeOfTable(self.cjList)
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(self.dialogWidth, 142)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()
            local function cellClick()
                -- body
            end
            local cellData = self.cjList[idx + 1]
            local width = 524
            if cellData then
                local vo = acQdjmVoApi:getAcVo()
                local cfg = acQdjmVoApi:getAcCfg()
                
                local cellBg = G_addSp(cell, ccp(self.dialogWidth/2,142/2), "acMmmy_cellBg1.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
                G_addLb(cellBg, ccp(13,G_getH(cellBg)-16), getlocal("ac_qdjm_prog_title",{math.min((vo.prog or 0),cellData.n),cellData.n}), G_getLS(20,18), {anchorCcp=ccp(0,0.5)})

                local itemPosX,itemPosY,itemW,itemS = 25,50,80,90
                for k, v in pairs(FormatItem(cellData.r)) do
                    G_addItem(cellBg, self.layerNum, ccp(itemPosX, itemPosY), itemW, v, {anchorCcp=ccp(0,0.5), touchNum=5, isShowNum=true})
                    itemPosX = itemPosX + itemS
                end

                if (vo.prog or 0) >= cellData.n then
                    if vo.prd and vo.prd["i"..(cellData.index)] == 1 then
                        G_addLb(cellBg, ccp(G_getW(cellBg)-90,45), getlocal("activity_hadReward"), G_getLS(20,18), {anchorCcp=ccp(0.5,0.5)})
                    else
                        local function takeReward()
                            local function callBackFunc()
                                self:refreshcjList()
                                self.tv2:reloadData()
                                if self.closeCallBack then
                                    self.closeCallBack()
                                end
                                if self.dataTb and self.dataTb.callBack then
                                    self.dataTb.callBack()
                                end
                            end
                            acQdjmVoApi:takeProgReward(callBackFunc)
                        end
                        local btn = G_addSp(cellBg, ccp(G_getW(cellBg)-90,45), "acMmmy_btn1.png", {anchorCcp=ccp(0.5,0.5), childNum=1, scale=1, callFun=takeReward,layerNum=self.layerNum, touchNum=3})
                        G_addLb(btn, getCenterPoint(btn), getlocal("daily_scene_get"), G_getLS(22,18), {anchorCcp=ccp(0.5,0.5)})
                    end
                else
                    local function gotoFunc()
                        self:closeNew()
                    end
                    local btn = G_addSp(cellBg, ccp(G_getW(cellBg)-90,45), "acMmmy_btn2.png", {anchorCcp=ccp(0.5,0.5), childNum=1, scale=1, callFun=gotoFunc,layerNum=self.layerNum, touchNum=3})
                    G_addLb(btn, getCenterPoint(btn), getlocal("activity_heartOfIron_goto"), G_getLS(22,18), {anchorCcp=ccp(0.5,0.5)})
                end
            end
            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
    
        elseif fn=="ccTouchEnded"  then
           
        end
    end
    local tvH = self.dialogHeight - 52
    local hd= LuaEventHandler:createHandler(callBack2)
    self.tv2=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.dialogWidth, tvH - 15),nil)
    self.tv2:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv2:setPosition(ccp(0,10))
    self.bgLayer:addChild(self.tv2)
end

function acQdjmProgSD:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
	end
end
