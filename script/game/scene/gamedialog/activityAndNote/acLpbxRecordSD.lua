acLpbxRecordSD=newSmallDialog:new()

function acLpbxRecordSD:new(tabIndex, poolData)
	local nc = {
    }
    setmetatable(nc, self)
    self.reportData = {{},{},{},{},{}}
    self.dialogHeight = 720
    self.dialogWidth = 540

	self.__index=self
	return nc
end

function acLpbxRecordSD:initContent()
	-- 页签按钮
    self.vo = acLpbxVoApi:getAcVo()

    self.addTableViewForbidSp = true -- 增加屏蔽层
    self.tvForbidCfg = { {self.dialogHeight - 50, 15}, 8}
    
    self.reportData = self.dataTb.log or {}
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function()end)
    local rect=CCSizeMake(self.dialogWidth - 6,30)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(200)
    touchDialogBg:setAnchorPoint(ccp(0.5,0.5))
    touchDialogBg:setPosition(ccp(self.dialogWidth / 2,30))
    self.bgLayer:addChild(touchDialogBg,20)
    local str = getlocal("ac_ftyx_lottery_record_tips")
    local tips = G_addWrapLb(touchDialogBg,ccp(self.dialogWidth / 2,15),str,G_getLS(20,16),self.dialogWidth - 6,{anchorCcp=ccp(0.5, 0.5),lbType="center",fColor = ccc3(244,135,57)})

    self:initTab2Layer()
end

function acLpbxRecordSD:initTab2Layer()
    local function callBack2(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            if(next(self.reportData)==nil)then
                return 0
            end
            return SizeOfTable(self.reportData)
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(self.dialogWidth, 142)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()
            local function cellClick()
                -- body
            end
            local cellData = self.reportData[idx + 1]
            local width = 524
            if cellData then
                local type = cellData[1]
                local titlePic = type == 1 and "ac_ftyx_tf_2.png" or "ac_ftyx_tf_1.png"
                local titleStr =  type == 1 and "ac_lpbx_record_tips1" or "ac_lpbx_record_tips2"

                local bkg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg9.png", CCRect(9, 9, 2, 2),function()end)
                bkg:setAnchorPoint(ccp(0.5, 0.5))
                bkg:setPosition(ccp(self.dialogWidth / 2, 142 / 2))
                bkg:setContentSize(CCSize(width, 140))
                local bW,bH,bX,By = G_getW(bkg),G_getH(bkg),G_getPx(bkg),G_getPy(bkg)
                local floor = G_addSp(bkg,ccp(0,bH),titlePic,{anchorCcp = ccp(0,1)})
                if type == 1 and cellData[2] and cellData[2] > 1 then
                    titleStr = "ac_lpbx_record_tips3"
                end
                local title = G_addLb(floor, ccp(10,G_getH(floor) / 2),getlocal(titleStr),G_getLS(20, 16),{anchorCcp=ccp(0, 0.5)})
                local time = G_addLb(floor, ccp(bW - 3,G_getH(floor) / 2),G_getDataTimeStr(cellData[4]),G_getLS(20, 16),{anchorCcp=ccp(1, 0.5)})
               
                --奖励
                local mW = 80
                local rd = FormatItem(cellData[3],nil,true)
                for key, value in pairs(rd) do
                    local x = 70 + (key - 1) * (mW + 10)
                    G_addItem(cell,self.layerNum + 1,ccp(x,13),mW,value,{isShowNum = true,touchNum = 5,anchorCcp = ccp(0.5,0)})
                end                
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

function acLpbxRecordSD:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
	end
end
