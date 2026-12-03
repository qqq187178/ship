shipFormationGemDebrisSD=newSmallDialog:new()

function shipFormationGemDebrisSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    nc.dialogWidth = 540
    nc.dialogHeight = 372
    self.selectArr = {}
    self.selectIndex = nil
	return nc
end

function shipFormationGemDebrisSD:initOtherParams(params)
    self.gid = params.gid
end

function shipFormationGemDebrisSD:initContent()

    local gemDebrisCfg = shipFormationVoApi:getGemSPCfg(self.gid)
    local gemCfg = shipFormationVoApi:getGemCfg(gemDebrisCfg.gid)
    local timeTickStr = GetTimeStrForFleetSlot(gemCfg.batteryTime)
    local rate = gemCfg.rate
    
    local gemIcon = shipFormationVoApi:createGemDebrisIcon(self.gid,self.bgLayer,ccp(30,self.dialogHeight - 81),{noTouch = true,layerNum = self.layerNum,anchorCcp = ccp(0,1)})
    local ltime = G_addWrapLb(self.bgLayer,ccp(149,self.dialogHeight - 114),getlocal("sf_gem_debris_nj",{timeTickStr}),G_getLS(20,16),350, {anchorCcp=ccp(0,0.5), lbType="left", childNum=1})
    local ti = G_addWrapLb(self.bgLayer,ccp(149,self.dialogHeight - 151),getlocal("sf_gem_debris_zz",{rate[1],rate[2]}),G_getLS(20,16),350, {anchorCcp=ccp(0,0.5), lbType="left", childNum=1})

     --拼合
     local function clickBtn2()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        eventDispatcher:dispatchEvent("shipFormation.ChangeGem",{type = "xiangqian"})
        shipFormationVoApi:showFMMergeGemDialog(self.layerNum,1,1)
        self:close()
    end
    local btn2,btn2M,btn2Lb= G_addBtn(self.bgLayer,self.layerNum,ccp(self.dialogWidth / 2,49),getlocal("sf_merge_btn"),"newUI_btn4.png","newUI_btn4.png",clickBtn2,{anchorCcp = ccp(0.5,0)})
end

function shipFormationGemDebrisSD:tick()
  
end

function shipFormationGemDebrisSD:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end





