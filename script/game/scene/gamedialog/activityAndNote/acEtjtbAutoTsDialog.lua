acEtjtbAutoTsDialog=newSmallDialog:new()

function acEtjtbAutoTsDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    nc.dialogWidth = 540
    nc.dialogHeight = 360
    self.taskData = nil;
	return nc
end

function acEtjtbAutoTsDialog:initContent()
	-- 页签按钮
    self.vo = acEtjtbVoApi:getAcVo()
    local strArr = {
       getlocal("ac_etjtb_auto_pop_info1"),
       getlocal("ac_etjtb_auto_pop_info2"),
       getlocal("ac_etjtb_auto_pop_info3"),
       getlocal("ac_etjtb_auto_pop_info4"),
       getlocal("ac_etjtb_auto_pop_info5"),
       getlocal("ac_etjtb_auto_pop_info6"),
    }
   
    local y = self.dialogHeight - 80
    for i =1,# strArr do
        local tips = G_addWrapLb(self.bgLayer, ccp(65,y),strArr[i],G_getLS(20,16),420,{anchorCcp=ccp(0,0.5),lbType = "left"})
        y =  G_getPy(tips) - G_getH(tips) / 2 - 15
    end

    --已经探索
    local function chooseReward()
        if self.dataTb.okCallBack then
            self.dataTb.okCallBack()
        end
        self:close()
    end
    --getlocal("ac_etjtb_auto_pop_btn")
    G_addBtn(self.bgLayer,self.layerNum + 1,ccp(self.dialogWidth / 2,55),"","newUI_btn4.png","newUI_btn4.png",chooseReward,{anchorCcp = ccp(0.5,0.5)})
    local rd1 = FormatItem(self.vo.acCfg.acProp1, nil, true)
    local addIcon,iconScale1,iconBg1= G_getItemIcon(rd1[1],50,true,self.layerNum + 10)
    addIcon:setTouchPriority(-(self.layerNum - 1) * 20 - 20)
    iconBg1:setVisible(false)
    addIcon:setAnchorPoint(ccp(0.5,0.5))
    addIcon:setPosition(ccp(self.dialogWidth / 2 - 25,55))
    self.bgLayer:addChild(addIcon,2)
    local num = acEtjtbVoApi:getAutoPropNums()
    G_addLb(self.bgLayer,ccp(G_getPx(addIcon) + 20,G_getPy(addIcon)),"x" ..num,G_getLS(20,16))
end

function acEtjtbAutoTsDialog:dispose()
    
end




