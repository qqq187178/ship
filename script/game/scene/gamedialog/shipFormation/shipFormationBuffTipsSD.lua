shipFormationBuffTipsSD=newSmallDialog:new()

function shipFormationBuffTipsSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    nc.dialogWidth = 540
    nc.dialogHeight = 370
    self.bkg = "newUI_bkg26.png"
    self.closeBtnPic = "newUI_closeBtn4.png"
    self.bgRect = CCRect(268, 50, 1, 1)
    G_ap("public/shipFormation/shipFormationImage2")
	return nc
end

function shipFormationBuffTipsSD:initOtherParams(params)
    
end

function shipFormationBuffTipsSD:initContent()
    local contentbg = G_addSp(self.bgLayer,ccp(self.dialogWidth / 2,self.dialogHeight - 55),"ship_fm_dwxg_f.png",{anchorCcp = ccp(0.5,1)})
    local tips1 = G_addWrapLb(self.bgLayer,ccp(self.dialogWidth / 2,self.dialogHeight / 2),getlocal("ship_formation_buff_text"),G_getLS(20,18),500, {anchorCcp=ccp(0.5,0.5), lbType="center", childNum=1})

     --跳转会议
    local function clickBtn()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        shipFormationVoApi:showMainDialog(self.layerNum,"bssc")
        eventDispatcher:dispatchEvent("shipFormation.ChangeGem",{type = "openProduce"})
        self:close()
    end

    local btn = G_addBtn(self.bgLayer,self.layerNum,ccp(self.dialogWidth / 2,27),getlocal("ship_formation_buff_btn"),"newUI_btn5.png","newUI_btn5.png",clickBtn,{anchorCcp = ccp(0.5,0)})
end

function shipFormationBuffTipsSD:dispose()
    G_rp("public/shipFormation/shipFormationImage2")
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end



