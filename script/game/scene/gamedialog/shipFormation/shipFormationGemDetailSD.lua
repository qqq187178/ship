shipFormationGemDetailSD=newSmallDialog:new()

function shipFormationGemDetailSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    nc.dialogWidth = 540
    nc.dialogHeight = 372
    nc.needRefresh = true
    self.selectArr = {}
    self.selectIndex = nil
	return nc
end

function shipFormationGemDetailSD:initOtherParams(params)
    self.gdata = params.gdata
end

function shipFormationGemDetailSD:initContent()

    local gemIcon = shipFormationVoApi:createGemIcon(self.gdata,self.bgLayer,ccp(30,self.dialogHeight - 81),{noTouch = true,layerNum = self.layerNum,anchorCcp = ccp(0,1)})
    local ltime = G_addWrapLb(self.bgLayer,ccp(149,self.dialogHeight - 114),"",G_getLS(20,16),350, {anchorCcp=ccp(0,0.5), lbType="left", childNum=1})
    local ti = G_addWrapLb(self.bgLayer,ccp(149,self.dialogHeight - 151),getlocal("ship_formation_gem_zz",{self.gdata[2] or 0}),G_getLS(20,16),350, {anchorCcp=ccp(0,0.5), lbType="left", childNum=1})
    self.gemTime = ltime
    local timeTickStr,nowDay = shipFormationVoApi:getGemTime(self.gdata)
    self.gemTime:setString(timeTickStr)

    local isZp = shipFormationVoApi:getGemIsZp(self.gdata[5])

     --分配
     local function clickBtn2()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        eventDispatcher:dispatchEvent("shipFormation.ChangeGem",{type = "xiangqian"})
        if isZp then    --调整宝石
            local gemByPlanData = shipFormationVoApi:getGemByPlanData(self.gdata[5])
            if gemByPlanData then
                shipFormationVoApi:showPlanEditDialog(self.layerNum,gemByPlanData.l,gemByPlanData.p)
            end
        else               --镶嵌默认给个编队1 方案1
            shipFormationVoApi:showPlanEditDialog(self.layerNum,1,1)
        end
        self:close()
    end

    local btn2,btn2M,btn2Lb= G_addBtn(self.bgLayer,self.layerNum,ccp(81,49),getlocal("ship_formation_gem_btn1"),"newUI_btn4.png","newUI_btn4.png",clickBtn2,{anchorCcp = ccp(0,0)})

    local function clickBtn3()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        local callback = function()
            local function resetfunc()
                G_showTipsDialog(getlocal("alliance_successfulOperation"))
				eventDispatcher:dispatchEvent("shipFormation.ChangeGem",{type = "resolve"})
                self:close()
            end
            shipFormationVoApi:shipFormationResolve(self.gdata[5],resetfunc)
        end
        local rd = shipFormationVoApi:getGemFjNum(self.gdata)
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),callback,getlocal("dialog_title_prompt"),getlocal("ship_formation_resolve_tips",{rd.num}),nil,self.layerNum+10)
    end
    --分解
    if not isZp then
        local btn3 = G_addBtn(self.bgLayer,self.layerNum,ccp(299,49),getlocal("ship_formation_gem_btn2"),"newUI_btn5.png","newUI_btn5.png",clickBtn3,{anchorCcp = ccp(0,0)})
    else
        btn2M:setPositionX(self.dialogWidth / 2 - 78)
        btn2Lb:setString(getlocal("ship_formation_point_btn4"))
    end
end

function shipFormationGemDetailSD:tick()
    if self.needRefresh == true then
        if self.gemTime and tolua.cast(self.gemTime, "CCLabelTTF") then
            local timeTickStr,nowDay = shipFormationVoApi:getGemTime(self.gdata)
            if nowDay > 0 then
                self.gemTime:setString(timeTickStr)
            end
        end
    end
end

function shipFormationGemDetailSD:dispose()
    self.needRefresh = false
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end





