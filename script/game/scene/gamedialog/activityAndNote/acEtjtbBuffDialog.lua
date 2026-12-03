acEtjtbBuffDialog=newSmallDialog:new()

function acEtjtbBuffDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    nc.dialogWidth = 540
    nc.dialogHeight = 360
    self.taskData = nil;
	return nc
end

function acEtjtbBuffDialog:initContent()
	-- 页签按钮
    self.vo = acEtjtbVoApi:getAcVo()
    
    local y = self.dialogHeight - 115
    for key, value in pairs(self.vo.b) do
        local buffsp = G_addSp(self.bgLayer,ccp(100,y),"ac_etjtb_buff.png",{anchorCcp = ccp(0.5,0.5),scale = 0.75})
        local str = getlocal("ac_etjtb_buff_" ..key,{[1] = value,[2] = self.vo.acCfg.buffList[key].value})
        local tips = G_addWrapLb(self.bgLayer, ccp(150,y),str,G_getLS(20,16),320,{anchorCcp=ccp(0,0.5),lbType = "left"})
        y =  G_getPy(buffsp) - G_getH(buffsp) / 2 - 40
    end
    --已经探索
    local function chooseReward()
        self:close()
    end
    G_addBtn(self.bgLayer,self.layerNum + 1,ccp(self.dialogWidth / 2,55),getlocal("ac_etjtb_buff_pop_btn"),"newUI_btn4.png","newUI_btn4.png",chooseReward,{anchorCcp = ccp(0.5,0.5)})
end

function acEtjtbBuffDialog:dispose()
    
end




