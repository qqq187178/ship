acJjswBuffSD=newSmallDialog:new()

function acJjswBuffSD:new(idx)
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	self.idx = idx
	return nc
end

function acJjswBuffSD:dispose()
    
end

function acJjswBuffSD:initContent()
    self:initLayer(self.contentBg)

    self.addTableViewForbidSp = true -- 增加屏蔽层
end

function acJjswBuffSD:initLayer(layer)
	local vo = acJjswVoApi:getAcVo()
    local cellHeight = 130
    local dataList = acJjswVoApi:getAcCfg("position")[self.idx]
    local cellNum = SizeOfTable(dataList)
    local listTv = nil
    -- 显示部队列表
    local function showTvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return cellNum
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(self.conW, cellHeight)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local index = idx + 1
            local cellData = dataList[index]
            if cellData then
            	local bkg = G_addSp(cell, ccp(self.conW*0.5,cellHeight), "ac_jjsw_cellBkg.png", {anchorCcp=ccp(0.5,1)})
            	local fnLb = G_addLb(cell, ccp(100, cellHeight*0.5+3), getlocal("ac_jjsw_buff_fight"), G_getLS(20,18), {anchorCcp=ccp(0.5, 0)})
            	local fiStr = math.min(cellData.str, (vo.posStr[self.idx] or 0)).."/"..cellData.str
            	G_addLb(cell, ccp(100, cellHeight*0.5-3), fiStr, G_getLS(20,18), {anchorCcp=ccp(0.5, 1)})

            	local titleStr
                local sx = 190
                local posY = 10
                local iw = 70
            	if cellData.key=="ew" then
            		titleStr = "ac_jjsw_task_item_title"

                    local rdTv = nil
                    local function checkTvScroll()
                        if listTv and listTv:getScrollEnable()==true and listTv:getIsScrolled()==false and rdTv and rdTv:getScrollEnable()==true and rdTv:getIsScrolled()==false then
                            return true
                        else
                            return false
                        end
                    end
	                
                    local function eventHandler(handler,fn,idx,cel)
                        local rdTb = FormatItem(acJjswVoApi:getAcCfg(cellData.value),nil,true)
                        if fn=="numberOfCellsInTableView" then
                            return #rdTb
                        elseif fn=="tableCellSizeForIndex" then
                            local tmpSize = CCSizeMake(80, iw)
                            return  tmpSize
                        elseif fn=="tableCellAtIndex" then
                            local cell=CCTableViewCell:new()
                            cell:autorelease()

                            local v = rdTb[idx+1]
                            -- local showFangDaJing, touchPriority = G_checkItemIsShowFdj(v)
                            -- G_addItem(cell, self.layerNum, ccp(0,0), iw, v, {showFdj=showFangDaJing, touchNum=3, callFun=checkTvScroll, anchorCcp=ccp(0,0), isShowNum=true})
                            local icon = G_getItemIcon(v,iw,true,self.layerNum)
                            icon:setPosition(0,0)
                            icon:setAnchorPoint(ccp(0,0))
                            icon:setTouchPriority(-(self.layerNum-1)*20-3)
                            icon:setIsSallow(false)
                            cell:addChild(icon,1)

                            local lb=GetTTFLabel("x"..FormatNumber(v.num),20)
                            lb:setAnchorPoint(ccp(1,0))
                            lb:setPosition(ccp(iw-5,0))
                            cell:addChild(lb,2)

                           return cell
                        elseif fn=="ccTouchBegan" then
                            return true
                        elseif fn=="ccTouchMoved" then
                        elseif fn=="ccTouchEnded"  then
                        elseif fn=="ccScrollEnable" then
                        end
                    end
                    local hd= LuaEventHandler:createHandler(eventHandler)
                    rdTv=LuaCCTableView:createHorizontalWithEventHandler(hd,CCSizeMake(320, iw),nil)
                    rdTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
                    rdTv:setPosition(sx, 10)
                    rdTv:setAnchorPoint(ccp(0,0))
                    bkg:addChild(rdTv)
	            else
                    local buffValue = acJjswVoApi:getBuff(self.idx, cellData.str)
	            	titleStr = "ac_jjsw_buff_desc"
		            local iconBg = G_addSp(bkg, ccp(sx,posY), "iconBg_blue.png", {anchorCcp=ccp(0,0), scale=iw/100})
	            	if self.idx==1 then
		            	G_addSp(iconBg, G_getC(iconBg), "ac_jjsw_buff_speed.png", {anchorCcp=ccp(0.5,0.5)})
                        G_addWrapLb(cell, ccp(300, cellHeight*0.4), getlocal("buff_name_b104", {buffValue*100}), G_getLS(20,18), 220, {anchorCcp=ccp(0, 0.5)})
		            elseif self.idx==3 then
		            	G_addSp(iconBg, G_getC(iconBg), "ac_jjsw_buff_get.png", {anchorCcp=ccp(0.5,0.5)})
                        G_addWrapLb(cell, ccp(300, cellHeight*0.4), getlocal("buff_name_b105", {buffValue*100}), G_getLS(20,18), 220, {anchorCcp=ccp(0, 0.5)})
		            end
	            end
	            G_addLb(cell, ccp(350, cellHeight-12), getlocal(titleStr), 18, {anchorCcp=ccp(0.5, 1)})
                if (vo.posStr[self.idx] or 0)>=cellData.str then
                    G_addSp(bkg, ccp(G_getW(bkg), 0), "ac_jjsw_gou.png", {anchorCcp=ccp(1,0), childNum=6})
                end
            end

            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded"  then
        end
    end

    local hd=LuaEventHandler:createHandler(showTvCallBack)
    listTv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.conW,self.conH-10),nil)
    listTv:setPosition(0,5)
    listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    listTv:setMaxDisToBottomOrTop(50)
    layer:addChild(listTv)
end





