-- 出生点控制器
TDBirthplaceCtr = {
	curBNum=0, --当前第几波
	maxBNum=0,
	nextStartTime=0, --距离下一次开始时间
	chapterCfg={}, --当前关卡配置
	nextBirthTimeTb={}, --每个出生点下一次派出的时间
	makeOverNum=0,
	startCellTb={},
}

function TDBirthplaceCtr:init()
	self.chapterCfg=TDMapSceneVoApi:getCurChapterCfg()
    self.nextStartTime=self.chapterCfg.roundStartTime[self.curBNum+1]
    self.maxBNum=self.chapterCfg.rounds
    self.startCellTb=TDMapSceneVoApi:getStartCellTb()

    -- eventDispatcher:addEventListener("td.makeMonster.over",self.makeOver)
end

function TDBirthplaceCtr:dispose()
	self.curBNum=0
	self.maxBNum=0
	self.nextStartTime=0
	self.chapterCfg={}
	self.nextBirthTimeTb={}
	self.makeOverNum=0
	self.startCellTb={}
end

--距离下一次开始时间
function TDBirthplaceCtr:getNextStartTime()
	return self.nextStartTime
end

-- 当前第几波
function TDBirthplaceCtr:getCurBNum()
	return self.curBNum
end

-- 一共几波
function TDBirthplaceCtr:getMaxBNum()
	return self.maxBNum
end

-- 开始下一波
function TDBirthplaceCtr:startNext()
	self.curBNum=self.curBNum+1
	self.nextStartTime=self.chapterCfg.roundStartTime[self.curBNum+1]

	for k,v in pairs(self.startCellTb) do
		if self.chapterCfg.startRid[k][self.curBNum]>0 then
			local bCfg=TDMapSceneVoApi:getTdCfg().roundList[self.chapterCfg.startRid[k][self.curBNum]]
			v:makeMonster(bCfg, self.chapterCfg.isShowTime[k]==1)
		end
	end


end

function TDBirthplaceCtr:isGameOver()
	if self.curBNum>=self.maxBNum then
		local isMakeOver=true
		for k,v in pairs(self.startCellTb) do
			if v:isMakeOver()==false then
				isMakeOver=false
			end
		end
		return isMakeOver
	else
		return false
	end
end

function TDBirthplaceCtr:tick()
	-- 下一波倒计时
	if self.nextStartTime~=nil then
		if self.nextStartTime==0 then
			self:startNext()
	    end
	    if self.nextStartTime then
	    	self.nextStartTime=self.nextStartTime-1
	    end
	end
	-- 
	for k,v in pairs(self.startCellTb) do
		v:tick()
	end
end

function TDBirthplaceCtr:fastTick(dt)
	for k,v in pairs(self.startCellTb) do
		v:fastTick(dt)
	end
end
