alienArmsResChooseSD = newSmallDialog:new()

function alienArmsResChooseSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function alienArmsResChooseSD:initContent()
    G_addLb(self.bgLayer,ccp(270,self.dialogHeight-80),getlocal("alienArms_chooseRes"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})

    self.choosed = alienArmsVoApi:getChooseIdx()
    self.rewards = FormatItem(alienArmsCfg.kexuan,nil,true)

    local callfun = function(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local callfun2 = function(isMoved)
        self.isMoved = isMoved
    end
    self.tv=G_addTv(self.bgLayer,ccp(20,10),self.layerNum,CCSizeMake(500,self.dialogHeight-120),callfun,callfun2,100,math.ceil(#self.rewards/5),{anchorCcp=ccp(0,0)})
end

function alienArmsResChooseSD:tvHandler(cell,idx,cellH)
    for i=1,5,1 do
        local index = idx*5+i
        if self.rewards[index] then
            local item = self.rewards[index]
            local cb = function()
                self.choosed = index
                self.tv:reloadData()
                return true
            end
            G_addItem(cell,self.layerNum,ccp(100*i-50,50),80,item,{anchorCcp=ccp(0.5,0.5),isShowNum=true,callFun=cb,touchNum=4})
            if self.choosed == index then
                G_addSp(cell,ccp(100*i-50,50),"alienArms_choosed.png",{anchorCcp=ccp(0.5,0.5),scale=0.8})
            end
        end
    end
end

function alienArmsResChooseSD:closeNew()
    local cb = function(fn,data)
        local ret, sData = base:checkServerData(data)
        if ret == true and sData.data.alienarms then
            alienArmsVoApi:formatData(sData.data.alienarms)
            eventDispatcher:dispatchEvent("alienArms.selectRes",{})
            self:close()
        end
    end
    socketHelper:alienArms_chooseReward(cb,self.choosed)
end