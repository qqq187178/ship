acJdgfCjSD=newSmallDialog:new()

function acJdgfCjSD:new(tabIndex, poolData)
	local nc = {
    }
    setmetatable(nc, self)
    self.cjList = {{},{},{},{},{}}
    self.dialogHeight = 720
    self.dialogWidth = 540

	self.__index=self
    G_ap("public/acFtyx/acFtyx1")           
	return nc
end

function acJdgfCjSD:initContent()
	-- 页签按钮
    self.vo = acJdgfVoApi:getAcVo()

    self.addTableViewForbidSp = true -- 增加屏蔽层
    self.tvForbidCfg = { {self.dialogHeight - 50, 5}, 8}
    
    self.cjList = acJdgfVoApi:getCjList() 
    self:initTab2Layer()
end

function acJdgfCjSD:initTab2Layer()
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
                local type = cellData.type
                local titlePic = type == 1 and "ac_ftyx_tf_2.png" or "ac_ftyx_tf_1.png"

                local bkg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg9.png", CCRect(9, 9, 2, 2),function()end)
                bkg:setAnchorPoint(ccp(0.5, 0.5))
                bkg:setPosition(ccp(self.dialogWidth / 2, 142 / 2))
                bkg:setContentSize(CCSize(width, 140))
                local bW,bH,bX,By = G_getW(bkg),G_getH(bkg),G_getPx(bkg),G_getPy(bkg)
                local floor = G_addSp(bkg,ccp(0,bH),titlePic,{anchorCcp = ccp(0,1)})
              
                local title = G_addLb(floor, ccp(10,G_getH(floor) / 2),cellData.str,G_getLS(20, 16),{anchorCcp=ccp(0, 0.5)})
               
                --奖励
                local mW = 80
                local rd = FormatItem(cellData.r,nil,true)
                for key, value in pairs(rd) do
                    local x = 20 + (key - 1) * (mW + 10)
                    G_addItem(cell,self.layerNum,ccp(x,55),mW,value,{isShowNum = true,touchNum = 5,anchorCcp = ccp(0,0.5)})
                end         

               
                local btnFunc = function()
                    if cellData.state == 1 then
                        acJdgfVoApi:requestLevelReward(function()
                            if G_checkCanRrefreshAfterRequest(self) == true then
                                if self.tv2 then
                                    self.cjList = acJdgfVoApi:getCjList()
                                    local recordPoint = self.tv2:getRecordPoint()
                                    self.tv2:reloadData()
                                    self.tv2:recoverToRecordPoint(recordPoint)
                                end
                            end
                        end)
                    else
                        self:close()
                    end
                end
                local able = true
                local bimg = "newUI_btn4.png"
                local btnStr = getlocal("activity_heartOfIron_goto")
                if cellData.state == 1 then
                    bimg = "newUI_btn6.png"
                    btnStr = getlocal("daily_scene_get")
                elseif cellData.state == 2 then
                    btnStr = getlocal("activity_hadReward")
                    able = false
                end
                local rewardBtn = G_addBtn(cell, self.layerNum, ccp(G_getW(bkg) - 15,22), btnStr,bimg,bimg, btnFunc, {anchorCcp=ccp(1,0), scale=0.9,fsize=G_getLS(22,16)/1})
                rewardBtn:setEnabled(able)
                cell:addChild(bkg)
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

function acJdgfCjSD:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
	end
end
