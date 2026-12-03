
shipFormationPlanDialog=commonDialog:new()

function shipFormationPlanDialog:new(layerNum,notCheckGuid)
    
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.selectPlan = 1
    --下拉框
    G_ap("public/acJjjg/acJjjgImages")
    return nc
end

function shipFormationPlanDialog:initTableView()

    G_addSp_noPlist(self.bgLayer, "public/shipFormation/ship_fm_plan_bg.jpg", ccp(0,G_SH-75), {anchorCcp=ccp(0, 1), childNum=0})

    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end

   
    -- local propNode = shipFormationVoApi:showPropListNode(self.layerNum,self) 
    -- self.bgLayer:addChild(propNode,10)
    -- propNode:setPosition(ccp(10,G_SH - 130))
    -- self.propNode = propNode

    self.planData = shipFormationVoApi:getShipList()

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd1= LuaEventHandler:createHandler(callBack)
    self.tv1=LuaCCTableView:createHorizontalWithEventHandler(hd1,CCSizeMake(G_SW,700),nil)
    self.tv1:setPosition(ccp(0,G_SH - 850))
    self.tv1:setMaxDisToBottomOrTop(80)
    self.tv1:setTableViewTouchPriority(-(self.layerNum-1)*20-7)
    self.bgLayer:addChild(self.tv1,1)

    local function dialogListener(event,data)
        if G_checkCanRrefreshAfterRequest(self) then
            if data.type == "resetAll" then     
                if self.tv1 then
                    self.tv1:reloadData()
                end
            elseif data.type == "closePlan" then
                self:close()
            end
        end
    end
    self.dialogListener=dialogListener
    eventDispatcher:addEventListener("shipFormation.ChangeGem",self.dialogListener)

    local btnY = G_isIPad(55,185)

    --玩法介绍
    local function yysxFunc()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        shipFormationVoApi:showFMInfoDialog(self.layerNum + 1)
    end
    G_addBtn(self.bgLayer, self.layerNum, ccp(40,btnY), nil, "ship_fm_info.png", "ship_fm_info.png", yysxFunc, {anchorCcp=ccp(0.5, 0)})

    --仓库
    local function callFunc()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        shipFormationVoApi:showFMBagDialog(self.layerNum + 1)
    end
    G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW - 130,btnY), nil, "ship_fm_clck.png", "ship_fm_clck.png", callFunc, {anchorCcp=ccp(0.5, 0)})


    --属性加成
    local function callFunc()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        shipFormationVoApi:showAttrBounSD(self.layerNum + 1)
    end
    G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW - 40,btnY), nil, "ship_fm_jc.png", "ship_fm_jc.png", callFunc, {anchorCcp=ccp(0.5, 0)})

     --如果有被卸下的宝石提示
     if shipFormationVoApi:isShowGemTips() then
        shipFormationVoApi:showGemTipsSD(self.layerNum + 1)
    end

    if(otherGuideMgr.isGuiding and otherGuideMgr.curStep and otherGuideMgr.curStep==207)then
        otherGuideMgr:toNextStep()
    end
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function shipFormationPlanDialog:eventHandler(handler,fn,idx,cel)
    local cellH = 750
    if fn=="numberOfCellsInTableView" then
        return SizeOfTable(self.planData)
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(177,cellH)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local function clickPlan(t1,t2,tag)
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            if self.tv1 and self.tv1:getScrollEnable()==true and self.tv1:getIsScrolled()==true then
                return 
            end
            -- if tag > 1 then
            --     G_showTipsDialog("缺少图片和配置")
            --     return
            -- end
            local planId = shipFormationVoApi:getActivePlanId(tag)
            shipFormationVoApi:showPlanEditDialog(self.layerNum + 1,tag,planId)
        end
        local index = idx + 1
        local celldata = self.planData[index]
        local y = index % 2 == 0 and 0 or 50
        if celldata then
            local able = shipFormationVoApi:isOnePointActive(index)
            local pIcon1 = G_addSp(cell,ccp(0,y),"ship_fm_pIcon" .. index .. ".png",{isGray = true,layerNum = self.layerNum,callFun = clickPlan,anchorCcp = ccp(0,0),tag = index})
            local pIcon = G_addSp(cell,ccp(0,y),"ship_fm_pIcon" .. index .. ".png",{layerNum = self.layerNum,callFun = clickPlan,anchorCcp = ccp(0,0),tag = index})
            pIcon1:setVisible(not able)
            pIcon:setOpacity(able and 255 or 0)
            local t_bg = G_addSp(pIcon,ccp(G_getW(pIcon) / 2,103),"ship_fm_pfnd.png",{layerNum = self.layerNum,anchorCcp = ccp(0.5,0.5)})
            local t_plan = G_addWrapLb(t_bg, ccp(G_getW(t_bg) / 2,G_getH(t_bg) / 2), celldata.pname, G_getLS(22,20),140, {anchorCcp=ccp(0.5,0.5), lbType="center"})
            
            local n_bg = G_addSp(pIcon,ccp(G_getW(pIcon) / 2,G_getH(pIcon) - 80),"ship_fm_mz_f.png",{layerNum = self.layerNum,anchorCcp = ccp(0.5,0.5)})
            local t_name = G_addWrapLb(n_bg, ccp(7,G_getH(n_bg) / 2),celldata.name, G_getLS(20,18),150, {anchorCcp=ccp(0,0.5), lbType="left"})
            
            local sg = G_addSp(pIcon,getCenterPoint(pIcon),"ship_fm_eff_sg_1.png",{childNum=2,anchorCcp=ccp(0.5,0.5),noTouch=true})
            local ac1 = G_getImageSequenceAnimate("ship_fm_eff_sg_",1,10,0.1)
            local ac2 = G_getImageSequenceAnimate("ship_fm_eff_sg_",1,1,1)
            local seq = G_getActionSequence({ac1,ac2})
            sg:runAction(CCRepeatForever:create(seq))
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

function shipFormationPlanDialog:dispose()
    G_rp("public/acJjjg/acJjjgImages")
    G_rj("public/shipFormation/ship_fm_plan_bg.jpg")
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
     eventDispatcher:removeEventListener("shipFormation.ChangeGem",self.dialogListener)
end




