dormitoryFurnDetailDialog = smallDialog:new()

function dormitoryFurnDetailDialog:new(fid,source,rid,pos)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.fid = fid
    self.source = source
    self.rid = rid
    self.pos = pos
    G_ap("public/dormitory/dormitoryImage")
    
    G_ap("public/dormitory/dormitoryImage")
    return nc
end

function dormitoryFurnDetailDialog:init(layerNum,dialogSize,acDialog)
    self.layerNum = layerNum
    self.acDialog = acDialog

	local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png", CCRect(268, 50, 1, 1),function()end)
    self.dialogLayer=CCLayer:create()
	self.bgLayer=dialogBg
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.bgSize=dialogSize
	self.bgLayer:setContentSize(self.bgSize)

    self.isTouch = true
    local function touchDialog()
        if self.isTouch~=nil then
            PlayEffect(audioCfg.mouseClick)
            self:close()
        end
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchDialog);
    touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(ccp(0,0))
    self.dialogLayer:addChild(touchDialogBg,1);
	
	self.dialogLayer:addChild(self.bgLayer,1)
	self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
	self.dialogLayer:setBSwallowsTouches(true)
    self.dialogLayer:setPosition(ccp(G_SW/2,G_SH/2))
    self.dialogLayer:setAnchorPoint(ccp(0.5,0.5))

    local titleLb = GetTTFLabelWrap(getlocal("dormitory_jjxq"),24,CCSizeMake(self.bgSize.width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
	titleLb:setPosition(self.bgSize.width*0.5, self.bgSize.height-24)
	dialogBg:addChild(titleLb,2)

    local function nilFunc()
    	self:close()
	end

    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",nilFunc,nil,nil,nil)
    closeBtnItem:setAnchorPoint(CCPointMake(0,1))    
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-9)
    closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width-8,self.bgSize.height-8))
    dialogBg:addChild(closeBtn)

    G_addSp(self.bgLayer,ccp(280,self.bgSize.height-50),"newUI_bkg10.png",{anchorCcp=ccp(0.5,1),childNum=0})

    if self.source ~= 1 then
        local vo = dormitoryVoApi:getFurnVoById(self.fid)
        local cfg = dormitoryVoApi:getFurnCfgById(vo.FID)

        local pic = dormitoryVoApi:getFurnInDetail(self.fid)
        pic:setPosition(130,self.bgSize.height-150)
        pic:setAnchorPoint(ccp(0.5,0.5))
        self.bgLayer:addChild(pic)

        G_addWrapLb(self.bgLayer,ccp(240,self.bgSize.height-100),getlocal("dormitory_"..vo.FID.."_name")..(vo.lv>0 and "+"..vo.lv or ""),G_getLS(20,16),280,{anchorCcp=ccp(0,0.5),fColor=G_ColorBlue})
        G_addWrapLb(self.bgLayer,ccp(240,self.bgSize.height-140),getlocal("dormitory_mgd",{dormitoryVoApi:getFurnMgd(self.fid)}),G_getLS(20,16),200,{anchorCcp=ccp(0,0.5)})

        local attr = dormitoryVoApi:getFurnAttr(self.fid)
        for k,v in pairs(attr) do
            local nameStr,valueStr = dormitoryVoApi:getAttUpStr(v)
            nameStr:setPosition(260,self.bgSize.height-140-40*k)
            self.bgLayer:addChild(nameStr)
            valueStr:setPosition(260+nameStr:getContentSize().width*0.7,self.bgSize.height-140-40*k)
            self.bgLayer:addChild(valueStr)
            -- G_addLb(self.bgLayer,ccp(280,self.bgSize.height-160-40*k),dormitoryVoApi:getAttUpStr(v),G_getLS(20,16),{anchorCcp=ccp(0,0.5)})
        end

        if cfg.shipType then
            local spAttr = dormitoryVoApi:getFurnSpAttr(self.fid)[1]
            local str = dormitoryVoApi:formatSpAttr(Split(spAttr[4],"_")[#Split(spAttr[4],"_")],cfg.shipType,cfg.quality == 6 and spAttr[2][vo.lv+1] or spAttr[2],vo.lv)
            self.spAttrStr = G_addWrapLb(self.bgLayer,ccp(280,self.bgSize.height-300),str,G_getLS(20,16),500,{anchorCcp=ccp(0.5,0.5),lbType="center"})
            G_addSp(self.bgLayer,ccp(80,self.bgSize.height-300),"dormitory_shipType"..cfg.shipType..".png",{anchorCcp=ccp(0.5,0.5)})
        end
    
        local btnStr = getlocal("accessory_unware")
        if self.source == 5 then
            btnStr = getlocal("armorMatrix_change")
        elseif self.source == 6 then
            btnStr = getlocal("accessory_ware")
        end
        if self.source == 2 or self.source == 4 or self.source == 5 or self.source == 6 then
            local cb1 = function()
                if self.source == 2 then
                    local cb = function(fn,data)
                        local ret, sData = base:checkServerData(data)
                        if ret == true then
                            dormitoryVoApi:onRefreshData(sData.data.dormitory)
                            -- self.acDialog.state = dormitoryVoApi:getRoomState(self.rid)
                            -- self.acDialog:showFurn()
                            self.acDialog.tv:reloadData()
                            dormitoryVoApi.mainMgdLb:setString(getlocal("dormitory_zmgd",{dormitoryVoApi:getTotalMgd()}))
                            dormitoryVoApi:resetRooms()
                            self:close()
                        end
                    end
                    socketHelper:dormitory_remove(self.rid,self.pos,cb)
                end
                if self.source == 4 then
                    local cb = function(fn,data)
                        local ret, sData = base:checkServerData(data)
                        if ret == true then
                            dormitoryVoApi:onRefreshData(sData.data.dormitory)
                            self.acDialog.state = dormitoryVoApi:getRoomState(self.rid)
                            self.acDialog:showFurn()
                            dormitoryVoApi.mainMgdLb:setString(getlocal("dormitory_zmgd",{dormitoryVoApi:getTotalMgd()}))
                            dormitoryVoApi:resetRooms()
                            self:close()
                        end
                    end
                    socketHelper:dormitory_remove(self.rid,self.pos,cb)
                end
                if self.source == 5 then
                    if self.rid and self.pos then
                        local cb = function(fn,data)
                            local ret, sData = base:checkServerData(data)
                            if ret == true then
                                dormitoryVoApi:onRefreshData(sData.data.dormitory)
                                -- self.acDialog.list = dormitoryVoApi:getScreenedFurn(self.acDialog.sel1,self.acDialog.sel2,self.acDialog.sel3)
                                -- self.acDialog.tv:reloadData()
                                self.acDialog.acDialog.state = dormitoryVoApi:getRoomState(self.rid)
                                self.acDialog.acDialog:showFurn()
                                dormitoryVoApi.mainMgdLb:setString(getlocal("dormitory_zmgd",{dormitoryVoApi:getTotalMgd()}))
                                dormitoryVoApi:resetRooms()
                                self.acDialog:close()
                                self:close()
                            end
                        end
                        socketHelper:dormitory_assemble(self.rid,self.fid,self.pos,cb)
                    end
                end
                if self.source == 6 then
                    if self.rid and self.pos then
                        local cb = function(fn,data)
                            local ret, sData = base:checkServerData(data)
                            if ret == true then
                                dormitoryVoApi:onRefreshData(sData.data.dormitory)
                                -- self.acDialog.list = dormitoryVoApi:getScreenedFurn(self.acDialog.sel1,self.acDialog.sel2,self.acDialog.sel3)
                                -- self.acDialog.tv:reloadData()
                                self.acDialog.acDialog.state = dormitoryVoApi:getRoomState(self.rid)
                                self.acDialog.acDialog:showFurn()
                                dormitoryVoApi.mainMgdLb:setString(getlocal("dormitory_zmgd",{dormitoryVoApi:getTotalMgd()}))
                                dormitoryVoApi:resetRooms()
                                self.acDialog:close()
                                self:close()
                            end
                        end
                        socketHelper:dormitory_assemble(self.rid,self.fid,self.pos,cb)
                    end
                end
            end
            self.changeBtn = G_addBtn(self.bgLayer,self.layerNum,ccp(120,70),btnStr,"newUI_btn4.png","newUI_btn4.png",cb1,{anchorCcp=ccp(0.5,0.5)})
        end

        if cfg.quality == 6 and self.source ~= 7 then
            G_addScale9Sp(self.bgLayer,ccp(5,110),"grayAlphaCommonBG.png",CCRect(0,0,0,0),CCSizeMake(550,320),{anchorCcp=ccp(0,0),childNum=0})
            self.tpNode = CCNode:create()
            self.tpNode:setPosition(0,0)
            self.bgLayer:addChild(self.tpNode)

            
            G_addSp(self.bgLayer,ccp(280,430),"newUI_titleBkg3.png",{anchorCcp=ccp(0.5,1)})
            G_addLb(self.bgLayer,ccp(280,430),getlocal("dormitory_gzxq"),G_getLS(20,16),{anchorCcp=ccp(0.5,1)})
            local attr
            local val
            for k,v in pairs(cfg.attr2) do
                attr = tostring(k)
                val = v
            end
            
            G_addSp(self.tpNode,ccp(140,320),"dormitory_newBg.png",{anchorCcp=ccp(0.5,0.5),scaleY=0.75})
            G_addSp(self.tpNode,ccp(420,320),"dormitory_newBg.png",{anchorCcp=ccp(0.5,0.5),scaleY=0.75})

            self.attrLb1 = G_addWrapLb(self.tpNode,ccp(140,320),dormitoryVoApi:formatSpAttr(attr,cfg.shipType,val,vo.lv),G_getLS(20,16),180,{anchorCcp=ccp(0.5,0.5),lbType="center"})
            
            self.attrLb2 = G_addWrapLb(self.tpNode,ccp(420,320),dormitoryVoApi:formatSpAttr(attr,cfg.shipType,val,vo.lv+1),G_getLS(20,16),180,{anchorCcp=ccp(0.5,0.5),lbType="center"})

            G_addSp(self.tpNode,ccp(280,320),"dormitory_jt.png",{anchorCcp=ccp(0.5,0.5)})

            self.nameLb1 = G_addLb(self.tpNode,ccp(140,382),"+"..vo.lv,G_getLS(20,16),{anchorCcp=ccp(0.5,0.5),fColor=G_ColorBlue})
            self.nameLb2 = G_addLb(self.tpNode,ccp(420,382),"+"..vo.lv+1,G_getLS(20,16),{anchorCcp=ccp(0.5,0.5),fColor=G_ColorBlue})

            self.icon1 = dormitoryVoApi:getFurnWhenSelect(self.fid,nil,true)
            self.icon1:setPosition(100,190)
            self.icon1:setAnchorPoint(ccp(0.5,0.5))
            self.icon1:setScale(0.8)
            self.tpNode:addChild(self.icon1)

            self.icon2 = dormitoryVoApi:getFurnWhenSelect(self.fid,nil,true,true)
            self.icon2:setPosition(280,190)
            self.icon2:setAnchorPoint(ccp(0.5,0.5))
            self.icon2:setScale(0.8)
            self.tpNode:addChild(self.icon2)

            self.have,self.need = dormitoryVoApi:getSelfAndNeed(self.fid)

            self.selfNumLb = G_addLb(self.tpNode,ccp(280,125),self.have.."/"..self.need,G_getLS(20,16),{anchorCcp=ccp(0.5,0.5),fColor=(self.have >= self.need and G_PropertyColor18 or G_ColorRed)})

            local cb = function()
                dormitoryVoApi:showSelectCost(self.layerNum+1,CCSizeMake(540,700),self,self.fid)
            end

            G_addSp(self.tpNode,ccp(460,190),"iconBg_red.png",{anchorCcp=ccp(0.5,0.5),scale=0.8})
            local select = G_addSp(self.tpNode,ccp(460,190),"dormitory_anyred.png",{anchorCcp=ccp(0.5,0.5),callFun=cb,scale=0.8})
            select:setTouchPriority(-(self.layerNum-1)*20-3)

            self.selected = 0
            self.selectedTb = {}
            self.ypNum = 0
            self.need2 = dormitoryVoApi:getNeedOther(self.fid)

            self.otherNumLb = G_addLb(self.tpNode,ccp(460,125),self.selected.."/"..self.need2,G_getLS(20,16),{anchorCcp=ccp(0.5,0.5),fColor=(self.selected >= self.need2 and G_PropertyColor18 or G_ColorRed)})

            G_addSp(self.tpNode,ccp(190,190),"dormitory_addPic.png",{anchorCcp=ccp(0.5,0.5)})
            G_addSp(self.tpNode,ccp(370,190),"dormitory_addPic.png",{anchorCcp=ccp(0.5,0.5)})

            local tupo = function()
                G_dayin(self.selectedTb)
                print(self.ypNum)
                if self.have < self.need or #self.selectedTb+self.ypNum < self.need2 then
                    G_showTipsDialog(getlocal("backstage9033"))
                    do return end
                end
                local cb = function(fn,data)
                    local ret, sData = base:checkServerData(data)
                    if ret == true then
                        dormitoryVoApi:onRefreshData(sData.data.dormitory)
                        dormitoryVoApi:addLvUpEffect(self.bgLayer,ccp(280,360))
                        self.icon1:removeFromParentAndCleanup(true)
                        self.icon2:removeFromParentAndCleanup(true)

                        local vo1 = dormitoryVoApi:getFurnVoById(self.fid)
                        local cfg1 = dormitoryVoApi:getFurnCfgById(vo.FID)

                        self.icon1 = dormitoryVoApi:getFurnWhenSelect(self.fid,nil,true)
                        self.icon1:setPosition(100,190)
                        self.icon1:setAnchorPoint(ccp(0.5,0.5))
                        self.icon1:setScale(0.8)
                        self.tpNode:addChild(self.icon1)

                        if vo1.lv < dormitoryVoApi:getMaxLevel() then
                            self.icon2 = dormitoryVoApi:getFurnWhenSelect(self.fid,nil,true,true)
                            self.icon2:setPosition(280,190)
                            self.icon2:setAnchorPoint(ccp(0.5,0.5))
                            self.icon2:setScale(0.8)
                            self.tpNode:addChild(self.icon2)

                            self.have,self.need = dormitoryVoApi:getSelfAndNeed(self.fid)
                            self.selfNumLb:setString(self.have.."/"..self.need)
                            self.selfNumLb:setColor(self.have >= self.need and G_PropertyColor18 or G_ColorRed)

                            self.selected = 0
                            self.selectedTb = {}
                            self.ypNum = 0
                            self.need2 = dormitoryVoApi:getNeedOther(self.fid)
                            self.otherNumLb:setString(self.selected.."/"..self.need2)
                            self.otherNumLb:setColor(self.selected >= self.need2 and G_PropertyColor18 or G_ColorRed)
                        -- else
                        --     self.selfNumLb:setVisible(false)
                        --     self.otherNumLb:setVisible(false)
                        end

                        self.nameLb1:setString("+"..vo1.lv)
                        self.nameLb2:setString("+"..vo1.lv+1)

                        local attr
                        local val
                        for k,v in pairs(cfg1.attr2) do
                            attr = tostring(k)
                            val = v
                        end
                        self.attrLb1:setString(dormitoryVoApi:formatSpAttr(attr,cfg1.shipType,val,vo1.lv))
                        if vo1.lv < dormitoryVoApi:getMaxLevel() then
                            self.attrLb2:setString(dormitoryVoApi:formatSpAttr(attr,cfg1.shipType,val,vo1.lv+1))
                        else
                            self.tpNode:setVisible(false)
                            self.tpBtn:setEnabled(false)
                            G_addSp(self.bgLayer,ccp(280,306),"dormitory_lvMaxBg.png",{anchorCcp=ccp(0.5,1)})
                            G_addWrapLb(self.bgLayer,ccp(280,365),dormitoryVoApi:formatSpAttr(attr,cfg.shipType,val,vo.lv),G_getLS(20,16),200,{anchorCcp=ccp(0.5,1),lbType="center"})
                            G_addWrapLb(self.bgLayer,ccp(280,250),getlocal("dormitory_ytpdzgdj"),G_getLS(20,16),400,{anchorCcp=ccp(0.5,1),lbType="center",fColor=G_ColorGreenNew})
                        end
                        local spAttr = dormitoryVoApi:getFurnSpAttr(self.fid)[1]
                        self.spAttrStr:setString(dormitoryVoApi:formatSpAttr(Split(spAttr[4],"_")[#Split(spAttr[4],"_")],cfg.shipType,cfg.quality == 6 and spAttr[2][vo.lv+1] or spAttr[2],vo.lv))
                        if self.source == 2 or self.source == 3 then
                            self.acDialog:changeTab()
                        end
                    end
                end
                socketHelper:dormitory_break(self.fid,self.selectedTb,self.ypNum,cb)
            end
            self.tpBtn,self.tpMenu = G_addBtn(self.bgLayer,self.layerNum,ccp(280,70),getlocal("breakthrough"),"newUI_btn5.png","newUI_btn5.png",tupo,{anchorCcp=ccp(0.5,0.5)})
            if vo.lv == dormitoryVoApi:getMaxLevel() then
                self.tpNode:setVisible(false)
                self.tpBtn:setEnabled(false)

                G_addSp(self.bgLayer,ccp(280,306),"dormitory_lvMaxBg.png",{anchorCcp=ccp(0.5,1)})

                local attr
                local val
                for k,v in pairs(cfg.attr2) do
                    attr = tostring(k)
                    val = v
                end
                G_addWrapLb(self.bgLayer,ccp(280,365),dormitoryVoApi:formatSpAttr(attr,cfg.shipType,val,vo.lv),G_getLS(20,16),200,{anchorCcp=ccp(0.5,1),lbType="center"})
                G_addWrapLb(self.bgLayer,ccp(280,250),getlocal("dormitory_ytpdzgdj"),G_getLS(20,16),400,{anchorCcp=ccp(0.5,1),lbType="center",fColor=G_ColorGreenNew})
            end
        end

        if self.source ~= 7 then
            local cb3 = function()
                dormitoryVoApi:showFj(self.layerNum+1,CCSizeMake(540,400),self,self.fid)
            end
            self.fjBtn,self.fjMenu = G_addBtn(self.bgLayer,self.layerNum,ccp(440,70),getlocal("decompose"),"newUI_btn5.png","newUI_btn5.png",cb3,{anchorCcp=ccp(0.5,0.5)})
            if self.tpBtn == nil and self.changeBtn == nil then
                self.fjMenu:setPosition(280,70)
            end
        end
        if self.changeBtn == nil and self.tpBtn ~= nil and self.fjBtn ~= nil then
            self.tpMenu:setPosition(180,70)
            self.fjMenu:setPosition(380,70)
        end
    else
        local pic = dormitoryVoApi:getFurnInDetail2(self.fid)
        pic:setPosition(130,self.bgSize.height-150)
        pic:setAnchorPoint(ccp(0.5,0.5))
        self.bgLayer:addChild(pic)

        G_addWrapLb(self.bgLayer,ccp(240,self.bgSize.height-100),getlocal("dormitory_"..self.fid.."_name",{0}),G_getLS(20,16),280,{anchorCcp=ccp(0,0.5)})
        G_addWrapLb(self.bgLayer,ccp(240,self.bgSize.height-140),getlocal("dormitory_mgd",{dormitoryVoApi:getFurnMgd2(self.fid)}),G_getLS(20,16),200,{anchorCcp=ccp(0,0.5)})

        local attr = dormitoryVoApi:getFurnAttr2(self.fid)
        for k,v in pairs(attr) do
            local nameStr,valueStr = dormitoryVoApi:getAttUpStr(v)
            nameStr:setPosition(240,self.bgSize.height-140-40*k)
            nameStr:setAnchorPoint(ccp(0,0.5))
            self.bgLayer:addChild(nameStr)
            valueStr:setPosition(240+nameStr:getContentSize().width,self.bgSize.height-140-40*k)
            self.bgLayer:addChild(valueStr)
            -- G_addLb(self.bgLayer,ccp(280,self.bgSize.height-160-40*k),dormitoryVoApi:getAttUpStr(v),G_getLS(20,16),{anchorCcp=ccp(0,0.5)})
        end

        local cfg = dormitoryVoApi:getFurnCfgById(self.fid)
        if cfg.shipType then
            local spAttr = dormitoryVoApi:getFurnSpAttr2(self.fid)[1]
            local str = dormitoryVoApi:formatSpAttr(Split(spAttr[4],"_")[#Split(spAttr[4],"_")],cfg.shipType,cfg.quality == 6 and spAttr[2][1] or spAttr[2],0)
            G_addWrapLb(self.bgLayer,ccp(280,self.bgSize.height-300),str,G_getLS(20,16),500,{anchorCcp=ccp(0.5,0.5),lbType="center"})
            G_addSp(self.bgLayer,ccp(80,self.bgSize.height-300),"dormitory_shipType"..cfg.shipType..".png",{anchorCcp=ccp(0.5,0.5)})
        end
    end

    G_rp("public/dormitory/dormitoryImage")
    return self.dialogLayer
end

function dormitoryFurnDetailDialog:dispose()
    G_rp("public/dormitory/dormitoryImage")
end